"""Local CI for Velocity: runs the full test suite for a commit, in the background.

  ci.py queue <commit> <why>   called by the git hooks; returns at once
  ci.py now                    test HEAD again
  ci.py status                 print the latest result

Turn the hooks on in a new clone with: git config core.hooksPath .githooks

Everything lives in ~/Library/Caches/VelocityCI. status.json there is what the story
tracker's desktop app reads. Commits are tested in a separate copy, so the checkout can
change during a run. One run at a time: if several commits arrive, the newest goes next.
"""
import fcntl, json, os, re, shutil, signal, subprocess, sys, time
from pathlib import Path

HOME = Path(os.environ.get("VELOCITY_CI_HOME") or Path.home() / "Library/Caches/VelocityCI")
SRC, LOG, RESULT = HOME / "src", HOME / "build.log", HOME / "result.xcresult"
STATUS, REQUEST, LOCK = HOME / "status.json", HOME / "request.json", HOME / "lock"
SIMULATOR = "Velocity CI"
WORKERS = 2  # simulators at once; more than 3 in total overloads the Mac
TIME_LIMIT = 45 * 60
# Hooks inherit GIT_* variables, and Xcode adds its own, so start from a clean environment.
ENV = {k: v for k, v in os.environ.items() if k in ("HOME", "USER", "LOGNAME", "TMPDIR", "DEVELOPER_DIR")}
ENV.update(PATH="/usr/bin:/bin:/usr/sbin:/sbin", LANG="en_US.UTF-8")


class CannotRun(Exception):
    """CI itself failed, which says nothing about the code."""


def out(*cmd, cwd=None):
    r = subprocess.run([str(c) for c in cmd], cwd=cwd, env=ENV, capture_output=True, text=True)
    if r.returncode:
        raise CannotRun(f"{' '.join(str(c) for c in cmd[:3])}: {(r.stderr or r.stdout).strip()[-300:]}")
    return r.stdout.strip()


def load(path):
    try:
        return json.loads(path.read_text())
    except (OSError, ValueError):
        return None


def write(path, value):
    tmp = path.with_suffix(f".{os.getpid()}.tmp")
    tmp.write_text(json.dumps(value, ensure_ascii=False))
    tmp.replace(path)


def report(run, **changes):
    run.update(changes, updated=int(time.time() * 1000))
    write(STATUS, run)


def queue(rev, why):
    repo = out("git", "rev-parse", "--show-toplevel", cwd=os.getcwd())
    sha = out("git", "rev-parse", rev + "^{commit}", cwd=repo)
    HOME.mkdir(parents=True, exist_ok=True)
    now, waiting = load(STATUS) or {}, load(REQUEST) or {}
    same = now.get("sha") == sha and (now.get("state") == "passed" or now.get("state") in ("building", "testing") and running())
    if why == "push" and (same or waiting.get("sha") == sha):
        return print(f"CI: {sha[:7]} is already {'waiting' if not same else now['state']}.")
    write(REQUEST, {"repo": repo, "sha": sha, "why": why})
    subprocess.Popen([sys.executable, os.path.abspath(__file__), "run"], cwd="/", env=dict(ENV, VELOCITY_CI_HOME=str(HOME)),
                     stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=open(HOME / "runner.log", "a"), start_new_session=True)
    print(f"CI: testing {sha[:7]} in the background.")


def running():
    with open(LOCK, "w") as f:
        try:
            fcntl.flock(f, fcntl.LOCK_EX | fcntl.LOCK_NB)
            return False
        except OSError:
            return True


def work():
    while REQUEST.exists():
        with open(LOCK, "w") as f:
            try:
                fcntl.flock(f, fcntl.LOCK_EX | fcntl.LOCK_NB)
            except OSError:
                return  # the run in progress picks the request up when it ends
            while (request := load(REQUEST)):
                REQUEST.unlink()
                test(**request)


def test(repo, sha, why):
    old = load(STATUS) or {}
    history = old.get("history", [])
    run = {"sha": sha, "why": why, "started": int(time.time() * 1000), "history": history}
    if "tests" in old:
        run["tests"], run["testsFrom"] = old["tests"], old.get("testsFrom")
    try:
        run["subject"] = out("git", "log", "-1", "--format=%s", sha, cwd=repo)
        run["branch"] = out("git", "rev-parse", "--abbrev-ref", "HEAD", cwd=repo)
        report(run, state="building")
        checkout(repo, sha)
        phone = simulator()
        base = ["xcodebuild", "-project", "Velocity.xcodeproj", "-scheme", "Velocity", "-derivedDataPath", HOME / "DerivedData",
                "-destination", f"platform=iOS Simulator,id={phone}"]
        LOG.write_text("")
        if xcodebuild(base + ["build-for-testing"]):
            errors = build_errors()
            if not errors:
                raise CannotRun("The build stopped without a compiler error. See build.log.")
            report(run, state="failed", stage="build", errors=errors[:20])
        else:
            report(run, state="testing")
            shutil.rmtree(RESULT, ignore_errors=True)
            code = xcodebuild(base + ["test-without-building", "-resultBundlePath", RESULT,
                                      "-parallel-testing-enabled", "YES", "-parallel-testing-worker-count", WORKERS])
            tests, failures = results()
            if not tests or code and not failures:
                raise CannotRun("The tests stopped before finishing. See build.log.")
            count = {k: sum(v == k for v in tests.values()) for k in ("pass", "fail", "skip")}
            report(run, state="failed" if failures else "passed", stage="tests", tests=tests, testsFrom={"sha": sha, "at": int(time.time() * 1000)}, count=count, failures=failures[:20])
    except Exception as error:  # always leave a result, so the tracker never shows a run that has died
        report(run, state="error", error=str(error)[:400])
    seconds = round(time.time() - run["started"] / 1000)
    entry = {k: run.get(k) for k in ("sha", "subject", "state", "why", "started")}
    entry.update(seconds=seconds, failed=len(run.get("failures", [])) or len(run.get("errors", [])))
    report(run, seconds=seconds, history=([entry] + history)[:12])


def checkout(repo, sha):
    """Checks the commit out in our own copy. It borrows the repo's objects, so nothing is fetched."""
    objects = os.path.realpath(os.path.join(repo, out("git", "rev-parse", "--git-common-dir", cwd=repo), "objects"))
    borrowed = SRC / ".git/objects/info/alternates"
    if not borrowed.exists() or borrowed.read_text().strip() != objects:
        shutil.rmtree(SRC, ignore_errors=True)
        out("git", "clone", "-q", "--shared", "--no-checkout", repo, SRC)
        borrowed.write_text(objects + "\n")
    out("git", "-c", "core.hooksPath=/dev/null", "checkout", "-q", "--force", "--detach", sha, cwd=SRC)
    out("git", "clean", "-fdq", cwd=SRC)


def simulator():
    """CI's own iPhone, so a run never touches one that's in use."""
    devices = json.loads(out("xcrun", "simctl", "list", "devices", "available", "-j"))["devices"]
    for group in devices.values():
        for d in group:
            if d["name"] == SIMULATOR:
                return d["udid"]
    runtimes = [r for r in json.loads(out("xcrun", "simctl", "list", "runtimes", "available", "-j"))["runtimes"] if r.get("platform") == "iOS"]
    if not runtimes:
        raise CannotRun("No iOS simulator is installed.")
    newest = max(runtimes, key=lambda r: [int(n) for n in r["version"].split(".")])
    kinds = {t["name"]: t["identifier"] for t in newest["supportedDeviceTypes"]}
    kind = kinds.get("iPhone 18 Pro") or next((v for k, v in kinds.items() if k.startswith("iPhone")), None)
    return out("xcrun", "simctl", "create", SIMULATOR, kind, newest["identifier"])


def xcodebuild(cmd):
    with open(LOG, "a") as log:
        p = subprocess.Popen(["caffeinate", "-i"] + [str(c) for c in cmd], cwd=SRC, env=ENV, stdout=log, stderr=log, start_new_session=True)
        try:
            return p.wait(TIME_LIMIT)
        except subprocess.TimeoutExpired:
            os.killpg(p.pid, signal.SIGKILL)
            raise CannotRun(f"Stopped after {TIME_LIMIT // 60} minutes.")


def build_errors():
    found = {}
    for m in re.finditer(r"^(?:(/[^\n:]+):(\d+)(?::\d+)?: )?(?:fatal )?error: (.+)$", LOG.read_text(errors="replace"), re.M):
        where = f"{m[1].split('/src/', 1)[-1]}:{m[2]}" if m[1] else ""
        found[where, m[3]] = {"where": where, "message": m[3][:300]}
    return list(found.values())


def results():
    data = json.loads(out("xcrun", "xcresulttool", "get", "test-results", "tests", "--path", RESULT))
    tests, failures = {}, []

    def walk(node, suite):
        kind = node.get("nodeType")
        if kind == "Test Suite":
            suite = node["name"]
        if kind == "Test Case":
            name = f"{suite}/{node['name'].split('(')[0]}"
            tests[name] = {"Passed": "pass", "Skipped": "skip", "Expected Failure": "pass"}.get(node.get("result"), "fail")
            if tests[name] == "fail":
                failures.append({"test": name, "message": (first_message(node) or "No message was recorded.")[:300]})
            return
        for child in node.get("children", []):
            walk(child, suite)

    for node in data["testNodes"]:
        walk(node, "")
    return tests, failures


def first_message(node):
    if node.get("nodeType") == "Failure Message":
        return node["name"]
    return next((m for m in map(first_message, node.get("children", [])) if m), None)


if __name__ == "__main__":
    command = sys.argv[1] if len(sys.argv) > 1 else "status"
    if command == "queue":
        queue(sys.argv[2], sys.argv[3])
    elif command == "now":
        queue("HEAD", "manual")
    elif command == "run":
        work()
    else:
        s = load(STATUS) or {"state": "No runs yet"}
        print(s["state"], s.get("sha", "")[:7], s.get("subject", ""), s.get("count", ""), s.get("error", ""))
        for f in s.get("failures", []) + s.get("errors", []):
            print(" ", f.get("test") or f["where"], "-", f["message"])
