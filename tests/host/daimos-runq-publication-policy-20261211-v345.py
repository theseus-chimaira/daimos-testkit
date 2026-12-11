#!/usr/bin/env python3
"""Narrow source policy for V345 optimistic queue publication.

This is a contract for this implementation, not a proof of all callers
or a general interrupt verifier.
"""
from pathlib import Path
import re
import sys


def check(source):
    errors = []
    def require(ok, message):
        if not ok:
            errors.append(message)
    start = source.index("proc_runq_add:")
    end = source.index("proc_runq_version_v345:", start)
    body = source[start:end]
    # Remove comments, blank lines, and normalize horizontal whitespace.
    body = "\n".join(" ".join(line.split(";", 1)[0].split())
                     for line in body.splitlines() if line.split(";", 1)[0].strip())
    # V347 shares the unchanged remove commit/unlock tail with the wake
    # transaction. Accept the new label only at the exact version increment.
    v347 = "proc_wakeup_match_v347:" in source
    v348 = "proc_runq_sleep_v348:" in source
    v349 = "proc_runq_timer_v349:" in source
    remove_entry = "proc_runq_sleep_v348" if v348 else "proc_runq_remove"
    if v348:
        require("proc_runq_remove:\npush 17,4\nsetz 4,\npushj 17,proc_runq_sleep_v348\npop 17,4\npopj 17,\nproc_runq_sleep_v348:" in body,
                "V348: ordinary unlink ABI")
        # The sleep branch uses the same validated predecessor and version.
        sleep = body.split("proc_runq_sleep_check_v348:\n", 1)[-1].split("\n.bss", 1)[0]
        expected = "\n".join((
            "hrrz 7,4", "skipn (7)", "jrst proc_runq_sleep_pending_v348",
            "proc_runq_sleep_cancel_v348:", "setz 5,", "jrst proc_runq_unlock_v345",
            "proc_runq_sleep_pending_v348:", "tlne 4,040000",
            "jrst proc_runq_sleep_signal_v348", "jrst proc_runq_sleep_publish_v348",
            "proc_runq_sleep_signal_v348:", "move 7,file_table", "move 7,-2(7)",
            "tlne 7,0116", "jrst proc_runq_sleep_cancel_v348", "trne 7,1",
            "jrst proc_runq_sleep_cancel_v348", "proc_runq_sleep_publish_v348:",
            "hrrz 7,2(5)", "hrrm 7,(6)", "move 7,2(5)",
            "tlz 7,PROC_STATE_LH_MASK+PROC_WAIT_LH_MASK", "ior 7,4", "hrr 7,4",
            "movem 7,2(5)", "movei 5,1", "jrst proc_runq_commit_v347"))
        if v349:
            expected = "\n".join(("tlne 4,0400000", "jrst proc_runq_timer_v349",
                "tlnn 4,PROC_WAIT_EVENT_LH", "jrst proc_runq_sleep_signal_v348", expected,
                "proc_runq_timer_v349:", "tlnn 4,040000", "jrst proc_runq_timer_prepare_v349",
                "move 7,file_table", "move 7,-2(7)", "tlne 7,016", "jrst proc_runq_sleep_cancel_v348",
                "trne 7,1", "jrst proc_runq_sleep_cancel_v348", "proc_runq_timer_prepare_v349:",
                "hrrz 2,proc_timer_clock", "andi 2,PROC_TIMER_CLOCK_MASK", "hrrz 3,4", "move 7,3",
                "add 7,2", "andi 7,PROC_TIMER_CLOCK_MASK", "hrr 4,7", "tlz 4,0440000",
                "tro 4,PROC_TIMER_TAG_RH", "skipn 7,proc_timer_next", "jrst proc_runq_timer_frontier_v349",
                "tlne 7,PROC_TIMER_DUE_LH", "jrst proc_runq_sleep_publish_v348", "hrrz 7,7", "sub 7,2",
                "andi 7,PROC_TIMER_CLOCK_MASK", "caml 3,7", "jrst proc_runq_sleep_publish_v348",
                "proc_runq_timer_frontier_v349:", "hrrz 7,4", "andi 7,PROC_TIMER_CLOCK_MASK",
                "hrli 7,PROC_TIMER_ACTIVE_LH", "movem 7,proc_timer_next", "jrst proc_runq_sleep_publish_v348"))
        require(sleep == expected, "V348/V349: unqualified sleep publication window")
        if v349:
            child = source.split("proc_wait_child:\n", 1)[-1].split("/**", 1)[0]
            child = "\n".join(" ".join(x.split(";", 1)[0].split()) for x in child.splitlines() if x.split(";", 1)[0].strip())
            require(child == "\n".join(("move 1,proc_current_slot", "jumpe 1,kret_neg1",
                "movsi 4,PROC_STATE_SLEEP+PROC_WAIT_CHILD_LH", "pushj 17,proc_runq_sleep_v348",
                "jumpe 5,proc_wait_intr_return", "pushj 17,proc_sched_resched_current",
                "jrst proc_wait_intr_return")), "V349: child must use atomic wait")
            timer = source.split("proc_sleep_ticks:\n", 1)[-1].split("/**", 1)[0]
            timer = "\n".join(" ".join(x.split(";", 1)[0].split()) for x in timer.splitlines() if x.split(";", 1)[0].strip())
            require(timer == "\n".join(("movsi 4,PROC_STATE_SLEEP+PROC_WAIT_EVENT_LH+0400000",
                "jrst proc_sleep_request_v349", "proc_sleep_user_ticks_v349:",
                "movsi 4,PROC_STATE_SLEEP+PROC_WAIT_INTR_LH+0400000", "proc_sleep_request_v349:",
                "hrrz 1,1", "jumpe 1,kret_zero", "hrr 4,1", "move 1,proc_current_slot",
                "jumpe 1,kret_neg1", "pushj 17,proc_runq_sleep_v348", "jumpe 5,kret_zero",
                "pushj 17,proc_sched_resched_current", "jrst kret_zero")), "V349: timer must use atomic wait")
        wait = source.split("proc_wait_event_common:\n", 1)[-1].split("proc_wait_intr_return:", 1)[0]
        wait = "\n".join(" ".join(x.split(";", 1)[0].split()) for x in wait.splitlines() if x.split(";", 1)[0].strip())
        require(wait == "\n".join(("skipe (1)", "jrst kret_zero", "skipn proc_current_slot", "jrst proc_wait_boot",
            "hrr 4,1", "tlo 4,PROC_STATE_SLEEP", "move 1,proc_current_slot", "pushj 17,proc_runq_sleep_v348",
            "jumpe 5,proc_wait_event_result_v348", "setom proc_sched_kick", "cono 0004,004002",
            "proc_wait_event_result_v348:", "tlne 4,040000", "jrst proc_wait_intr_return", "jrst kret_zero",
            "proc_wait_boot:", "skipn (1)", "jrst proc_wait_boot", "jrst kret_zero")), "V348: event must use atomic wait")
    if v347:
        require(body.count("proc_runq_commit_v347:") == 1 and
                "hrrm 7,(6)\nproc_runq_commit_v347:\naos proc_runq_version_v345" in body,
                "V347: shared commit must enter at version increment")
        body = body.replace("proc_runq_commit_v347:\n", "")
        wake = source.split("proc_wakeup_match_v347:\n", 1)[1].split(
            "; Test-only written-stack high-water.", 1)[0]
        wake = "\n".join(" ".join(line.split(";", 1)[0].split())
                         for line in wake.splitlines() if line.split(";", 1)[0].strip())
        # Do not admit a scan, call or extra write in the PI-off window.
        expected = "\n".join((
            "coni 0004,0", "cono 0004,000400", "camn 7,2(2)",
            "jrst proc_wakeup_publish_v347", "trne 0,000200",
            "cono 0004,000200", "jrst proc_wakeup_match_v347",
            "proc_wakeup_publish_v347:", "tlne 4,0400000",
            "jrst proc_wakeup_stopped_v347", "hrr 4,proc_runq_head",
            "movem 4,2(2)", "movem 3,proc_runq_head", "jrst proc_runq_commit_v347",
            "proc_wakeup_stopped_v347:", "movem 4,2(2)",
            "jrst proc_runq_unlock_v345"))
        require(wake.count("cono 0004,000400") == 1 and
                wake.endswith(expected), "V347: unqualified wake publication window")
        require("move 7,2(2)\nhrrz 5,7\ncamn 5,1" in wake and
                "tlnn 7,PROC_WAIT_EVENT_LH" in wake and
                "caie 5,PROC_STATE_SLEEP\ncain 5,PROC_STATE_STOP" in wake,
                "V347: wake must establish matching nonmember")
        if not v348:
            raced = source.split("proc_wait_raced:\n", 1)[-1].split("proc_wait_intr_return:", 1)[0]
            raced = "\n".join(" ".join(line.split(";", 1)[0].split())
                              for line in raced.splitlines() if line.split(";", 1)[0].strip())
            require(raced == "move 3,proc_current_slot\npushj 17,proc_wakeup_match_v347\njrst kret_zero",
                    "V347: raced wait must not rewrite a live link")
    def has(fragment):
        return "\n".join(fragment.splitlines()) in body
    for name in ("add", "remove"):
        entry = remove_entry if name == "remove" else "proc_runq_add"
        require(has(entry + ":\nmove 7,proc_runq_version_v345"),
                name + ": snapshot missing")
        require(has("coni 0004,0\ncono 0004,000400\ncame 7,proc_runq_version_v345\n"
                    "jrst proc_runq_" + name + "_retry_v345"),
                name + ": missing protected validation")
        require(has("proc_runq_" + name + "_retry_v345:\ntrne 0,000200\n"
                    "cono 0004,000200\njrst " + entry),
                name + ": retry must restore caller gate")
    require(has("proc_runq_add_check:\ncame 7,proc_runq_version_v345\njrst proc_runq_add"),
            "add: stale traversal")
    require(has("proc_runq_remove_scan:\ncame 7,proc_runq_version_v345\njrst " + remove_entry),
            "remove: stale traversal")
    require(has("camn 6,1\njrst proc_runq_add_present_v345") and
            has("proc_runq_add_present_v345:\ncame 7,proc_runq_version_v345\n"
                "jrst proc_runq_add\npopj 17,"),
            "duplicate membership must be checked before insertion")
    require(has("proc_runq_remove_absent_v345:\ncame 7,proc_runq_version_v345\n"
                "jrst " + remove_entry + ("\nsetz 5," if v348 else "") + "\npopj 17,"),
            "absence must be checked against version")
    require(has("caml 6,proc_slots\njrst proc_runq_add") and
            has("caml 5,proc_slots\njrst " + remove_entry),
            "stale wait channel must not be used as descriptor index")
    require(has("hrrm 0,2(5)\nmovem 1,proc_runq_head\n"
                "aos proc_runq_version_v345\nmove 0,7\njrst proc_runq_unlock_v345"),
            "add must publish link, head and version together")
    require(has("hrrz 7,2(5)\nhrrm 7,(6)\naos proc_runq_version_v345\n"
                "proc_runq_unlock_v345:\ntrne 0,000200\ncono 0004,000200"),
            "remove must publish link and version together")
    require(body.count("cono 0004,000400") == 2, "unexpected global PI-off path")
    require(body.count("aos proc_runq_version_v345") == 2, "unexpected version writer")
    # Pin the complete constant-length protected bodies, not just endpoints.
    add_window = body.split("proc_runq_add_new:\n", 1)[1].split(
        "\nproc_runq_add_retry_v345:", 1)[0]
    remove_window = body.split("proc_runq_remove_found:\n", 1)[1].split(
        "\nproc_runq_remove_done:", 1)[0]
    require(add_window == "\n".join((
        "coni 0004,0", "cono 0004,000400",
        "came 7,proc_runq_version_v345", "jrst proc_runq_add_retry_v345",
        "hlrz 6,2(5)", "andi 6,PROC_STATE_LH_MASK", "caie 6,PROC_STATE_RUN",
        "jrst proc_runq_unlock_v345", "move 7,0", "move 0,proc_runq_head",
        "hrrm 0,2(5)", "movem 1,proc_runq_head", "aos proc_runq_version_v345",
        "move 0,7", "jrst proc_runq_unlock_v345")),
        "add: unqualified protected instruction sequence")
    require(remove_window == "\n".join((
        "imuli 5,3", "add 5,proc_table", "coni 0004,0", "cono 0004,000400",
        "came 7,proc_runq_version_v345", "jrst proc_runq_remove_retry_v345",
        *(("jumpn 4,proc_runq_sleep_check_v348",) if v348 else ()),
        "hrrz 7,2(5)", "hrrm 7,(6)", "aos proc_runq_version_v345",
        "proc_runq_unlock_v345:", "trne 0,000200", "cono 0004,000200")),
        "remove: unqualified protected instruction sequence")
    require(re.search(r"(?m)^proc_runq_version_v345:\n\s*\.block 1\s*$", source) is not None,
            "version must occupy one word")
    return errors


def main():
    source = Path(sys.argv[1]).read_text()
    failures = check(source)
    if failures:
        raise SystemExit("\n".join(failures))
    mutations = (
        ("aos     proc_runq_version_v345", "setz    0,"),
        ("came    7,proc_runq_version_v345", "camn    7,proc_runq_version_v345"),
        ("cono    0004,000400", "jfcl"),
        ("trne    0,000200", "trnn    0,000200"),
        ("caml    6,proc_slots", "camg    6,proc_slots"),
        ("        move    7,0                    ; save the PI gate snapshot",
         "        pushj 17,proc_runq_add"),
    )
    for before, after in mutations:
        assert before in source
        assert check(source.replace(before, after, 1)), before
    if "proc_wakeup_match_v347:" in source:
        for before, after in (
                ("proc_runq_commit_v347:\n        aos", "        aos"),
                ("camn    7,2(2)", "came    7,2(2)"),
                ("jrst    proc_runq_commit_v347", "jrst    proc_runq_unlock_v345"),
                ("tlnn    7,PROC_WAIT_EVENT_LH", "jfcl")):
            assert before in source
            assert check(source.replace(before, after, 1)), before
        if "proc_runq_sleep_v348:" in source:
            extra = [("jumpn   4,proc_runq_sleep_check_v348", "jfcl"),
                     ("skipn   (7)", "jfcl"),
                     ("tlne    7,0116", "jfcl"),
                     ("movem   7,2(5)", "jfcl"),
                     ("pushj   17,proc_runq_sleep_v348\n        jumpe   5,proc_wait_event_result_v348", "pushj 17,proc_runq_remove")]
            if "proc_runq_timer_v349:" in source:
                extra += [("tlne    7,016", "jfcl"),
                          ("movem   7,proc_timer_next", "jfcl"),
                          ("tlz     4,0440000", "jfcl"),
                          ("movsi   4,PROC_STATE_SLEEP+PROC_WAIT_CHILD_LH", "setz 4,")]
            for before, after in extra:
                assert before in source
                assert check(source.replace(before, after, 1)), before
            print("%s runqueue publication source policy PASS; %d mutants rejected" %
                  ("V349" if len(extra) == 9 else "V348", 10 + len(extra)))
        else:
            print("V347 runqueue publication source policy PASS; ten mutants rejected")
    else:
        print("V345 runqueue publication source policy PASS; six mutants rejected")


if __name__ == "__main__":
    main()
