#!/usr/bin/env python3
"""Verify the startup checkpoints of World Rally Fever's DOS loader."""

import argparse
import ctypes
import os
from pathlib import Path
import re
import shutil
import struct
import subprocess
from tempfile import TemporaryDirectory
import wave


PROJECT_ROOT = Path(__file__).resolve().parents[1]


def verify_first_jump(runner, game_root):
    with TemporaryDirectory(prefix="wrf-runner-") as directory:
        executable = Path(directory) / "RALLY.EXE"
        shutil.copyfile(game_root / "WorldRal" / "RALLY.EXE", executable)
        expected = (
            "entry=1000:0000\n"
            "stack=1106:0200\n"
            "instruction=e9 7c 0f\n"
            "next=1000:0f7f\n"
        )
        result = subprocess.run(
            [runner, executable], check=True, capture_output=True, text=True, timeout=5
        )
        if result.stdout != expected:
            raise ValueError(f"unexpected trace:\n{result.stdout}")

        # Move the entry and stack to check that both come from the MZ header.
        with executable.open("r+b") as output:
            output.seek(0x0e)
            output.write(bytes.fromhex("10 01 34 12"))  # SS:SP = 0110:1234
            output.seek(0x14)
            output.write(bytes.fromhex("04 00 01 00"))  # CS:IP = 0001:0004
            output.seek(0x214)
            output.write(bytes.fromhex("e9 fd ff"))  # Signed displacement -3
        result = subprocess.run(
            [runner, executable], check=True, capture_output=True, text=True, timeout=5
        )
        expected_loop = (
            "entry=1001:0004\n"
            "stack=1110:1234\n"
            "instruction=e9 fd ff\n"
            "next=1001:0004\n"
        )
        if result.stdout != expected_loop:
            raise ValueError(f"unexpected trace from the modified MZ:\n{result.stdout}")

    print(expected, end="")
    print("PASS 1.1: executed both MZ entry jumps with header-derived registers")


def verify_roots(runner, game_root):
    with TemporaryDirectory(prefix="wrf-runner-") as directory:
        executable = Path(directory) / "RALLY.EXE"
        roots = Path(directory) / "ROOTS.DIR"
        shutil.copyfile(game_root / "WorldRal" / executable.name, executable)
        shutil.copyfile(game_root / "WorldRal" / roots.name, roots)
        command = [runner, "--step", "1.2", executable]

        def check_paths(byte_count, program, resources):
            expected = (
                f"roots_read_bytes={byte_count}\n"
                f"roots_program={program}\n"
                f"roots_resources={resources}\n"
                "next=1000:0fa3\n"
            )
            result = subprocess.run(command, check=True, capture_output=True, text=True, timeout=5)
            if result.stdout != expected:
                raise ValueError(f"unexpected ROOTS.DIR trace:\n{result.stdout}")
            return result.stdout

        trace = check_paths(22, r"C:\WorldRal", "C:\\wrf\\")

        # Use different contents and case to check the DOS lookup and the guest parser.
        roots.unlink()
        mixed_case = roots.with_name("rOoTs.DiR")
        alternate = b"C:\\ALTERNATE\r\nC:\\OTHER\\\r\n"
        mixed_case.write_bytes(alternate)
        check_paths(len(alternate), r"C:\ALTERNATE", "C:\\OTHER\\")
        mixed_case.unlink()

        missing = subprocess.run(command, capture_output=True, text=True, timeout=5)
        if (missing.returncode != 9
                or 'WRF loader error #9: file "roots.dir" not found.' not in missing.stdout
                or "roots_program=" in missing.stdout):
            raise ValueError(
                f"expected the game's missing-file exit 9, got {missing.returncode}:\n"
                f"{missing.stdout}{missing.stderr}"
            )

    print(trace, end="")
    print(missing.stdout, end="")
    print(f"PASS 1.2: parsed both ROOTS.DIR variants and observed DOS exit {missing.returncode}")


def verify_setup_dispatch(runner, game_root):
    with TemporaryDirectory(prefix="wrf-runner-") as directory:
        executable = Path(directory) / "RALLY.EXE"
        roots = Path(directory) / "ROOTS.DIR"
        shutil.copyfile(game_root / "WorldRal" / executable.name, executable)
        shutil.copyfile(game_root / "WorldRal" / roots.name, roots)
        command = [runner, "--step", "1.3", executable]

        def check_trace(expected):
            result = subprocess.run(command, check=True, capture_output=True, text=True, timeout=5)
            if result.stdout != expected:
                raise ValueError(f"unexpected startup dispatch trace:\n{result.stdout}")
            return result.stdout

        trace = check_trace(
            "memory_request=ffff\n"
            "memory_result=ax=8 bx=9010 cf=1\n"
            "video_previous=3\n"
            "video_mode=13\n"
            "dispatch_state=2\n"
            "dispatch_target=1000:0bdf\n"
            "next=1000:0ffe\n"
        )

        # Check the resize success path and prove the mode and handler come from the guest.
        with executable.open("r+b") as output:
            output.seek(0x11b1)
            output.write(bytes.fromhex("01 64"))  # MOV BX,6401h
            output.seek(0x11cf)
            output.write(b"\x03")  # MOV AX,0003h
            output.seek(0x11e6)
            output.write(b"\x01")  # MOV BYTE PTR DS:[04F1h],1
        check_trace(
            "memory_request=6401\n"
            "memory_result=ax=ff0 bx=6401 cf=0\n"
            "video_previous=3\n"
            "video_mode=3\n"
            "dispatch_state=1\n"
            "dispatch_target=1000:0af8\n"
            "next=1000:0ffe\n"
        )

    print(trace, end="")
    print("PASS 1.3: verified the memory probe, video mode and table-selected SETUP handler")


def verify_setup_exec(runner, game_root):
    with TemporaryDirectory(prefix="wrf-runner-") as directory:
        mounted_drive = Path(directory)
        program_directory = mounted_drive / "WorldRal"
        program_directory.mkdir()
        executable = program_directory / "RALLY.EXE"
        roots = program_directory / "ROOTS.DIR"
        shutil.copyfile(game_root / "WorldRal" / executable.name, executable)
        shutil.copyfile(game_root / "WorldRal" / roots.name, roots)
        command = [runner, "--step", "1.4", executable]
        state_offset = 0x810  # MZ header (200h) plus guest data offset (610h).
        state_size = 219

        def check_request(program_dir, expected_state):
            # RALLY initializes the control dword just before choosing handler 2.
            expected_state[0xcb:0xcf] = b"\x01\0\0\0"
            result = subprocess.run(command, check=True, capture_output=True, text=True, timeout=5)
            trace = dict(line.split("=", 1) for line in result.stdout.splitlines())
            expected = {
                "memory_request": "282",
                "memory_result": "ax=ff0 bx=282 cf=0",
                "exec_at": "1000:0a17",
                "exec_ax": "4b00",
                "exec_state": "2",
                "exec_name_at": "1000:0531",
                "exec_name": r"setup\setup.exe",
                "exec_path": f"C:\\{program_dir}\\setup\\setup.exe",
                "exec_params_at": "1000:0a94",
                "exec_params": "00" * 14,
                "state_source": expected_state.hex(),
                "state_vga": expected_state.hex(),
                "state_vga_after": "00",
            }
            for key, value in expected.items():
                if trace.get(key) != value:
                    raise ValueError(f"{key}: expected {value}, got {trace.get(key)}")
            return trace

        # This fixture contains only the parent and ROOTS.DIR. SETUP cannot be loaded.
        state = executable.read_bytes()[state_offset:state_offset + state_size]
        trace = check_request("WorldRal", bytearray(state))

        (mounted_drive / "Extra").mkdir()
        roots.write_bytes(b"C:\\EXTRA\r\nC:\\wrf\\\r\n")
        pattern = bytes(range(1, state_size + 1))
        with executable.open("r+b") as output:
            output.seek(state_offset)
            output.write(pattern)
        check_request("Extra", bytearray(pattern))

    print(f"{trace['exec_at']}: INT 21h AX={trace['exec_ax']} {trace['exec_path']}")
    print("A000:FA00: 219 bytes match DS:0610h; control dword at +CBh is 1")
    print("PASS 1.4: captured DOS EXEC before loading a child in both test cases")


def verify_setup_entry(runner, game_root):
    with TemporaryDirectory(prefix="wrf-runner-") as directory:
        program_directory = Path(directory) / "WorldRal"
        setup_directory = program_directory / "SETUP"
        setup_directory.mkdir(parents=True)
        executable = program_directory / "RALLY.EXE"
        setup = setup_directory / "SETUP.EXE"
        originals = game_root / "WorldRal"
        shutil.copyfile(originals / executable.name, executable)
        shutil.copyfile(originals / "ROOTS.DIR", program_directory / "ROOTS.DIR")
        command = [runner, "--step", "1.5", executable]

        missing = subprocess.run(command, capture_output=True, text=True, timeout=5)
        if (missing.returncode != 1 or "DOS EXEC failed, AX=2" not in missing.stderr
                or "child_entry=" in missing.stdout):
            raise ValueError(f"unexpected result with no SETUP.EXE:\n{missing.stdout}{missing.stderr}")

        def check_entry(entry_ip, opcode, state):
            result = subprocess.run(command, check=True, capture_output=True, text=True, timeout=5)
            trace = dict(line.split("=", 1) for line in result.stdout.splitlines())
            state[0xcb:0xcf] = b"\x01\0\0\0"  # RALLY's control dword after initialization.
            expected = {
                "exec_at": "1000:0a17",
                "exec_ax": "4b00",
                "exec_path": r"C:\WorldRal\setup\setup.exe",
                "parent_resume": "1000:0a19",
                "parent_stack": "1106:01dc",
                "parent_psp": "0ff0",
                "parent_paragraphs": "0282",
                "child_psp": "1273",
                "child_es": "1273",
                "child_parent_psp": "0ff0",
                "child_entry": f"1283:{entry_ip}",
                "child_entry_relative": f"0000:{entry_ip}",
                "child_stack": "15d9:0100",
                "child_opcode": opcode,
                "state_vga": state.hex(),
                "child_state_vga": state.hex(),
            }
            for key, value in expected.items():
                if trace.get(key) != value:
                    raise ValueError(f"{key}: expected {value}, got {trace.get(key)}")
            return trace

        shutil.copyfile(originals / "SETUP" / setup.name, setup)
        state = bytearray(executable.read_bytes()[0x810:0x810 + 219])
        trace = check_entry("005e", "fc", state)

        pattern = bytes(range(1, 220))
        with executable.open("r+b") as output:
            output.seek(0x810)
            output.write(pattern)
        with setup.open("r+b") as output:
            output.seek(0x14)
            output.write(bytes.fromhex("5f 00"))
            output.seek(0x9f)  # Header size 40h + new IP 005Fh.
            output.write(b"\x0f")  # Would raise an unsupported opcode error if executed.
        check_entry("005f", "0f", bytearray(pattern))

    print(f"RALLY suspended at {trace['parent_resume']}; child PSP {trace['child_psp']}")
    print(f"SETUP MZ entry {trace['child_entry_relative']}; opcode {trace['child_opcode'].upper()}")
    print("PASS 1.5: stopped at the child entry and verified all 219 shared VGA bytes")


def verify_protected_instruction(runner, game_root):
    with TemporaryDirectory(prefix="wrf-runner-") as directory:
        program_directory = Path(directory) / "WorldRal"
        setup_directory = program_directory / "SETUP"
        setup_directory.mkdir(parents=True)
        executable = program_directory / "RALLY.EXE"
        setup = setup_directory / "SETUP.EXE"
        originals = game_root / "WorldRal"
        shutil.copyfile(originals / executable.name, executable)
        shutil.copyfile(originals / "ROOTS.DIR", program_directory / "ROOTS.DIR")
        shutil.copyfile(originals / "SETUP" / setup.name, setup)
        command = [runner, "--step", "1.6", executable]

        def check_switch(load_segment, gdt):
            result = subprocess.run(command, check=True, capture_output=True, text=True, timeout=5)
            trace = dict(line.split("=", 1) for line in result.stdout.splitlines())
            expected = {
                "child_entry": f"{load_segment:04x}:005e",
                "child_opcode": "fc",
                "pe_write": f"{load_segment:x}:9e6 opcode=0f22c0",
                "protected_cr0": "1",
                "protected_gdt": f"{gdt:x}:86f",
                "protected_cs": f"8 base={load_segment * 16:x} limit=ffff access=19a",
                "protected_instruction": "8:9ee opcode=1f ds=0 sp=3d4",
                "protected_next": "8:9ef ds=8 sp=3d6",
            }
            for key, value in expected.items():
                if trace.get(key) != value:
                    raise ValueError(f"{key}: expected {value}, got {trace.get(key)}")
            return trace

        trace = check_switch(0x1283, 0x1df30)

        # Grow the parent by 14 paragraphs to move the child and its guest-built GDT.
        with executable.open("r+b") as output:
            output.seek(0x0bfd)
            output.write(bytes.fromhex("90 02"))
        check_switch(0x1291, 0x1e010)

        with setup.open("r+b") as output:
            output.seek(0x9e)
            output.write(b"\xf4")  # HLT at the MZ entry must not reach protected mode.
        halted = subprocess.run(command, capture_output=True, text=True, timeout=5)
        if (halted.returncode != 1 or "child_opcode=f4" not in halted.stdout
                or "protected_instruction=" in halted.stdout or "protected-mode CS" not in halted.stderr):
            raise ValueError(f"unexpected halt result:\n{halted.stdout}{halted.stderr}")

    print(f"Guest wrote CR0 at {trace['pe_write']}; CR0={trace['protected_cr0']}")
    print(f"Executed {trace['protected_instruction']} -> {trace['protected_next']}")
    print("PASS 1.6: executed POP DS using the protected-mode descriptor and stack")


def verify_le_jump(runner, game_root):
    with TemporaryDirectory(prefix="wrf-runner-") as directory:
        program_directory = Path(directory) / "WorldRal"
        setup_directory = program_directory / "SETUP"
        setup_directory.mkdir(parents=True)
        executable = program_directory / "RALLY.EXE"
        setup = setup_directory / "SETUP.EXE"
        originals = game_root / "WorldRal"
        shutil.copyfile(originals / executable.name, executable)
        shutil.copyfile(originals / "ROOTS.DIR", program_directory / "ROOTS.DIR")
        shutil.copyfile(originals / "SETUP" / setup.name, setup)
        command = [runner, "--step", "1.7", executable]

        def check_jump(base, stack, relative_displacement, target):
            result = subprocess.run(command, check=True, capture_output=True, text=True, timeout=5)
            trace = dict(line.split("=", 1) for line in result.stdout.splitlines())
            expected = {
                "le_object": f"1 base={base:x} entry_offset=ff70",
                "le_fixup": f"ecc target=fc0 value={base + 0xfc0:x}",
                "le_entry": f"860:{base + 0xff70:x} cs_base=0 cr0=1 code_bits=32",
                "le_stack": f"858:{stack:x} ss_base=0 object=2 offset=1000",
                "le_jump": f"opcode=e9 rel32={relative_displacement:x}",
                "le_next": f"860:{base + target:x} object_offset={target:x}",
            }
            for key, value in expected.items():
                if trace.get(key) != value:
                    raise ValueError(f"{key}: expected {value}, got {trace.get(key)}")
            return trace

        trace = check_jump(0x1f000, 0x84000, 0x287ef, 0x38764)

        # Move the objects one page and change the displacement in the original LE data.
        with executable.open("r+b") as output:
            output.seek(0x0bfd)
            output.write(bytes.fromhex("82 03"))
        with setup.open("r+b") as output:
            output.seek(0x18b71)
            output.write(bytes.fromhex("f7 87 02 00"))
        check_jump(0x20000, 0x85000, 0x287f7, 0x3876c)

        with setup.open("r+b") as output:
            output.seek(0x18b70)
            output.write(b"\x90")
        invalid = subprocess.run(command, capture_output=True, text=True, timeout=5)
        if (invalid.returncode != 1 or "expected an unprefixed JMP rel32" not in invalid.stderr
                or "le_next=" in invalid.stdout):
            raise ValueError(f"unexpected trace for non-JMP entry:\n{invalid.stdout}{invalid.stderr}")

    print(f"LE object {trace['le_object']}; {trace['le_entry']}")
    print(f"Executed JMP {trace['le_jump']} -> {trace['le_next']}")
    print("PASS 1.7: verified PMODE/W loading, relocation, and one 32-bit JMP")


def copy_setup_fixture(game_root, directory):
    game = Path(directory) / "WorldRal"
    for name in ("RALLY.EXE", "ROOTS.DIR", "SETUP/SETUP.EXE", "SETUP/SETUP.CFG"):
        destination = game / name
        destination.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(game_root / "WorldRal" / name, destination)
    return game


def verify_setup_config(runner, game_root):
    in_modify, in_close_write, in_open = 0x02, 0x08, 0x20
    notification = struct.Struct("iIII")
    libc = ctypes.CDLL(None, use_errno=True)
    with TemporaryDirectory(prefix="wrf-runner-") as directory:
        game = copy_setup_fixture(game_root, directory)
        cfg = game / "SETUP/SETUP.CFG"
        before = cfg.read_bytes()
        command = [runner, "--step", "1.8", game / "RALLY.EXE"]
        expected = [
            ("open", 0), ("close", 0), ("open", 0), ("read", 68), ("close", 0),
            ("truncate", 0), ("write", 68), ("close", 0),
        ]
        expected_events = [
            f"cfg_event={operation} handle=5 bytes={count} cf=0 path=WorldRal/SETUP/SETUP.CFG"
            for operation, count in expected
        ]

        def check_rewrite():
            fd = libc.inotify_init1(os.O_NONBLOCK | os.O_CLOEXEC)
            if fd < 0:
                raise OSError(ctypes.get_errno(), "inotify_init1")
            try:
                watch = libc.inotify_add_watch(fd, os.fsencode(cfg), in_modify | in_close_write | in_open)
                if watch < 0:
                    raise OSError(ctypes.get_errno(), "inotify_add_watch")
                run = subprocess.run(command, check=True, capture_output=True, text=True, timeout=5)
                messages = os.read(fd, 4096)
            finally:
                os.close(fd)

            cursor = 0
            masks = []
            while cursor < len(messages):
                wd, mask, _, name_length = notification.unpack_from(messages, cursor)
                cursor += notification.size + name_length
                if wd == watch:
                    masks.append(mask)
            final_open = max((index for index, mask in enumerate(masks) if mask == in_open), default=-1)
            if final_open < 0 or masks[-1] != in_close_write or in_modify not in masks[final_open + 1:-1]:
                raise ValueError(f"expected host open, modification, and close-write at end: {masks}")

            lines = run.stdout.splitlines()
            events = [line for line in lines if line.startswith("cfg_event=")]
            if events != expected_events:
                raise ValueError(f"unexpected DOS file trace:\n{run.stdout}")
            completion = lines[-1]
            if not re.fullmatch(
                r"cfg_complete=read=68 written=68 timer_irqs=[1-9][0-9]* cf=0 resumed=860:2f1c1",
                completion,
            ):
                raise ValueError(f"SETUP failed to return from closing the config: {completion}")
            if cfg.read_bytes() != before:
                raise ValueError("the rewritten SETUP.CFG differs from the supplied config")
            return events, completion

        events, completion = check_rewrite()
        with cfg.open("ab") as output:
            output.write(b"OLD-TAIL-" * 32)
        check_rewrite()

    print("\n".join(events))
    print(completion)
    print("PASS 1.8: host observed both rewrites, and the 288-byte tail was removed in the second run")


def verify_setup_return(runner, game_root):
    def run_case(game, child_exit, rally_exit):
        result = subprocess.run(
            [runner, "--step", "1.9", game / "RALLY.EXE"], capture_output=True, text=True, timeout=5
        )
        lines = result.stdout.splitlines()
        if result.returncode != rally_exit:
            raise ValueError(f"unexpected RALLY exit {result.returncode}:\n{result.stdout}{result.stderr}")
        trace = dict(line.split("=", 1) for line in lines if "=" in line)
        expected = (
            "exec_state=2",
            r"exec_path=C:\WorldRal\setup\setup.exe",
            "le_next=860:57764 object_offset=38764",
            "cfg_complete=read=68 written=68 ",
            f"setup_exit_request=860:2f24f ax=4c{child_exit:02x}",
            f"setup_exit_at=1283:d7c ah=4c al={child_exit:x}",
            "setup_state_vga=",
            "parent_restored=1000:0a19",
            "parent_restored_stack=1106:01dc",
            "parent_exec_cf=0",
            "parent_state_readback=",
            "parent_child_status_at=1000:0aa4",
            f"parent_child_status=ah=0 al={child_exit:x} cf=0",
        )
        ordered_lines = iter(lines)
        for checkpoint in expected:
            if not any(line.startswith(checkpoint) for line in ordered_lines):
                raise ValueError(f"missing or out-of-order checkpoint {checkpoint}:\n{result.stdout}")
        vga_state = bytes.fromhex(trace["setup_state_vga"])
        readback = bytes.fromhex(trace["parent_state_readback"])
        if len(vga_state) != 219 or readback != vga_state or readback[0xcb:0xcf] != b"\x01\0\0\0":
            raise ValueError("RALLY did not copy back the 219-byte VGA block and its control dword")
        return lines, trace

    def patch_fixture(path, offset, old, new):
        with path.open("r+b") as file:
            file.seek(offset)
            if file.read(len(old)) != old:
                raise ValueError(f"unexpected bytes in {path.name} at {offset:#x}")
            file.seek(offset)
            file.write(new)

    with TemporaryDirectory(prefix="wrf-runner-") as directory:
        # Leave out FADE and START. The runner must stop at EXEC before loading either one.
        base = copy_setup_fixture(game_root, Path(directory) / "base")
        lines, trace = run_case(base, child_exit=0, rally_exit=0)
        if [line for line in lines if line.startswith("exec_path=")] != [
            r"exec_path=C:\WorldRal\setup\setup.exe",
            r"exec_path=C:\WorldRal\logo\fade.exe",
        ] or trace["exec_at"] != "1000:0a17" or trace["exec_state"] != "a" or trace["exec_ax"] != "4b00":
            raise ValueError(f"RALLY did not request FADE in stage 10:\n{lines}")
        if bytes.fromhex(trace["state_source"])[0xcb:0xcf] != b"\0" * 4:
            raise ValueError("RALLY did not clear the control dword on the route to FADE")

        branch = copy_setup_fixture(game_root, Path(directory) / "branch")
        patch_fixture(branch / "RALLY.EXE", 0xdfb, bytes.fromhex("66 83 7c 0b 01"),
                      bytes.fromhex("66 83 7c 0b 02"))
        _, alternative = run_case(branch, child_exit=0, rally_exit=0)
        if alternative["exec_state"] != "1" or alternative["exec_path"] != r"C:\WorldRal\start\start.exe":
            raise ValueError("Changing RALLY's comparison did not lead to START")

        failure = copy_setup_fixture(game_root, Path(directory) / "failure")
        # Put 7 in AL and jump to SETUP's existing AH=4Ch termination routine.
        patch_fixture(failure / "SETUP/SETUP.EXE", 0x4181e, bytes.fromhex("83 f8 00 0f 84 26 76 fd ff"),
                      bytes.fromhex("b0 07 e9 28 76 fd ff 90 90"))
        failure_lines, _ = run_case(failure, child_exit=7, rally_exit=18)
        if sum(line.startswith("exec_path=") for line in failure_lines) != 1 or "(child error #7)" not in failure_lines:
            raise ValueError("RALLY did not take its error path for a nonzero SETUP exit")

    print("SETUP: INT 21h AH=4Ch AL=0. RALLY restored at 1000:0a19 with the VGA block intact.")
    print("RALLY: INT 21h AH=4Dh returned AL=0. Stage 10 requested LOGO/FADE.EXE (AX=4B00h).")
    print("PASS 1.9: also verified START dispatch and DOS exit propagation with code 7")


def run_opening_checkpoint(runner, game, step, *, timeout=5):
    result = subprocess.run(
        [runner, "--step", step, game / "RALLY.EXE"], capture_output=True, text=True, timeout=timeout
    )
    lines = result.stdout.splitlines()
    expected_paths = [
        r"exec_path=C:\WorldRal\setup\setup.exe",
        r"exec_path=C:\WorldRal\logo\fade.exe",
    ]
    number = int(step.split(".")[1])
    if number >= 5:
        expected_paths.append(r"exec_path=C:\WorldRal\logo\split.exe")
    if number >= 6:
        expected_paths.append(r"exec_path=C:\WorldRal\bigi\bigi.exe")
    if number >= 8:
        expected_paths.append(r"exec_path=C:\WorldRal\start\start.exe")
    if [line for line in lines if line.startswith("exec_path=")] != expected_paths:
        raise ValueError(f"unexpected startup EXEC sequence:\n{result.stdout}{result.stderr}")
    return result


def copy_fade_executable(game_root, game):
    fade = game / "LOGO/FADE.EXE"
    fade.parent.mkdir()
    shutil.copyfile(game_root / "WorldRal/LOGO/FADE.EXE", fade)
    return fade


def verify_fade_entry(runner, game_root):
    with TemporaryDirectory(prefix="wrf-runner-") as directory:
        game = copy_setup_fixture(game_root, directory)
        missing = run_opening_checkpoint(runner, game, "2.1")
        if (missing.returncode != 1 or "fade_exec_error=ax=2 cf=1" not in missing.stdout.splitlines()
                or missing.stdout.count("\nchild_entry=") != 1):
            raise ValueError(f"missing FADE did not fail DOS EXEC:\n{missing.stdout}{missing.stderr}")

        fade = copy_fade_executable(game_root, game)
        for entry, opcode in (("0406:000e", "50"), ("0406:000f", "06")):
            run = run_opening_checkpoint(runner, game, "2.1")
            if run.returncode != 0 or "fade_stub_relocated=" in run.stdout:
                raise ValueError(f"runner did not stop at the FADE MZ entry:\n{run.stdout}{run.stderr}")
            trace = dict(line.split("=", 1) for line in run.stdout.splitlines() if "=" in line)
            child_psp = int(trace["child_psp"], 16)
            expected = {
                "parent_resume": "1000:0a19",
                "parent_psp": trace["child_parent_psp"],
                "child_entry": f"{child_psp + 0x10 + 0x406:04x}:{entry[-4:]}",
                "child_entry_relative": entry,
                "child_opcode": opcode,
                "child_stack": f"{child_psp + 0x10 + 0x1581:04x}:0080",
                "child_state_vga": trace["state_vga"],
                "fade_video_mode": "13",
            }
            for key, value in expected.items():
                if trace.get(key) != value:
                    raise ValueError(f"{key}: expected {value}, got {trace.get(key)}")
            if len(bytes.fromhex(trace["child_state_vga"])) != 219:
                raise ValueError("FADE did not inherit the full shared VGA block")
            if entry == "0406:000e":
                original_entry = trace["child_entry"]
                with fade.open("r+b") as image:
                    image.seek(0x14)
                    image.write(b"\x0f\x00")  # Advance e_ip to the next packed stub instruction.

    print(f"PASS 2.1: FADE loaded at {original_entry}, and missing FADE returned AX=2, CF=1")


def verify_fade_unpack(runner, game_root):
    with TemporaryDirectory(prefix="wrf-runner-") as directory:
        game = copy_setup_fixture(game_root, directory)
        fade = copy_fade_executable(game_root, game)
        for psp in (0x1273, 0x1281):
            run = run_opening_checkpoint(runner, game, "2.2")
            if run.returncode != 0:
                raise ValueError(f"FADE did not unpack:\n{run.stdout}{run.stderr}")
            trace = dict(line.split("=", 1) for line in run.stdout.splitlines() if "=" in line)
            load = psp + 0x10
            stub = load + 0x406 + 0x115b
            expected = {
                "child_psp": f"{psp:04x}",
                "fade_stub_relocated": f"{stub:x}:2c instruction_le=82e8b2e",
                "fade_far_jump": f"{stub:x}:155",
                "fade_unpacked_entry": f"{load:x}:cc8 relative=0:cc8 pe=0",
                "fade_unpacked_stack": f"{load + 0x1551:x}:800 ds={psp:x} es={psp:x}",
                "fade_entry_memory": "before=b5fdb2dc after=5700a4e9",
            }
            for key, value in expected.items():
                if trace.get(key) != value:
                    raise ValueError(f"{key}: expected {value}, got {trace.get(key)}")
            if psp == 0x1273:
                with (game / "RALLY.EXE").open("r+b") as parent:
                    parent.seek(0x0bfd)
                    parent.write(bytes.fromhex("90 02"))  # Move the child's load segment by 0Eh.

        with fade.open("r+b") as image:
            image.seek(0x408e)
            image.write(b"\xf4")  # HLT in the packed stub must fail the unpacking checkpoint.
        stopped = run_opening_checkpoint(runner, game, "2.2")
        if (stopped.returncode != 1 or "FADE stopped before entering unpacked code" not in stopped.stderr
                or "fade_unpacked_entry=" in stopped.stdout):
            raise ValueError(f"halted stub incorrectly passed:\n{stopped.stdout}{stopped.stderr}")

    print("PASS 2.2: executed LZEXE's relocation and far JMP to unpacked code at two load segments")


def fade_logo_fixture(game_root, directory):
    game = copy_setup_fixture(game_root, directory)
    copy_fade_executable(game_root, game)
    return game


def byte_hash(data):
    checksum = 2166136261
    for byte in data:
        checksum = ((checksum ^ byte) * 16777619) & 0xffffffff
    return checksum


def check_image_reads(trace, image, prefix="logo", *, path=None):
    end = 0
    label = f"{prefix}_read=" + (f"path={path} " if path else "")
    for start, length, digest in re.findall(
        rf"^{re.escape(label)}offset=(\w+) bytes=(\w+)(?: buffer=\w+)? hash=(\w+)$", trace, re.MULTILINE
    ):
        offset = int(start, 16)
        count = int(length, 16)
        data = image[offset:offset + count]
        if count != len(data) or int(digest, 16) != byte_hash(data) or offset > end:
            raise ValueError(f"{prefix} read at {offset:#x} does not match the corresponding file bytes")
        end = max(end, offset + count)
    return end


def verify_fade_logo_read(runner, game_root):
    with TemporaryDirectory(prefix="wrf-runner-") as directory:
        game = fade_logo_fixture(game_root, directory)
        missing = run_opening_checkpoint(runner, game, "2.3")
        if (missing.returncode != 1 or "logo_open_error=ax=2 cf=1 path=LOGO/LOGO.DAT" not in missing.stdout
                or "logo_read=" in missing.stdout):
            raise ValueError(f"missing LOGO.DAT did not fail DOS open:\n{missing.stdout}{missing.stderr}")
        data = game / "LOGO/LOGO.DAT"
        shutil.copyfile(game_root / "WorldRal/LOGO/LOGO.DAT", data)
        image = data.read_bytes()
        run = run_opening_checkpoint(runner, game, "2.3")
        end = check_image_reads(run.stdout, image)
        if (run.returncode != 0 or "logo_open=handle=5 path=WorldRal/LOGO/LOGO.DAT" not in run.stdout
                or end < 0x4544 or "logo_frame=" in run.stdout or "logo_close=" in run.stdout):
            raise ValueError(f"FADE did not stop upon reading the first logo:\n{run.stdout}{run.stderr}")

    print("PASS 2.3: DOS read buffers match the first LOGO.DAT record, and a missing file returned AX=2, CF=1")


def verify_fade_logo_frames(runner, game_root):
    with TemporaryDirectory(prefix="wrf-runner-") as directory:
        game = fade_logo_fixture(game_root, directory)
        data = game / "LOGO/LOGO.DAT"
        shutil.copyfile(game_root / "WorldRal/LOGO/LOGO.DAT", data)
        image = data.read_bytes()
        run = run_opening_checkpoint(runner, game, "2.4", timeout=90)
        if (run.returncode != 0 or check_image_reads(run.stdout, image) != len(image)
                or run.stdout.count("logo_open=") != 2 or "fade_exit_at=" in run.stdout):
            raise ValueError(f"FADE did not stop after drawing and fading both logos:\n{run.stdout}{run.stderr}")
        frames = re.findall(r"^logo_frame=record=(\w+) vga_offset=(\w+) palette=(\w+) pixels=(\w+) "
                            r"width=(\d+) height=(\d+)$", run.stdout, re.MULTILINE)
        for offset, height in ((0, 53), (0x4544, 140)):
            start = offset + 772
            checksum = byte_hash(image[start:start + 320 * height])
            samples = [frame[1:] for frame in frames if int(frame[0], 16) == offset]
            if (len(samples) != 2 or samples[0][0] != samples[1][0]
                    or samples[0][1] == samples[1][1]
                    or any(int(frame[2], 16) != checksum or frame[3:] != ("320", str(height))
                           for frame in samples)):
                raise ValueError(f"missing VGA pixels or palette change for LOGO.DAT record {offset:#x}: {samples}")
        if not re.search(r"^fade_retrace_cycles=[1-9][0-9]*$", run.stdout, re.MULTILINE):
            raise ValueError("FADE did not pass a VGA retrace wait")

    print("PASS 2.4: matched both logos in VGA RAM and observed palette changes with the same pixels")


def verify_fade_return(runner, game_root):
    with TemporaryDirectory(prefix="wrf-runner-") as directory:
        game = fade_logo_fixture(game_root, directory)
        shutil.copyfile(game_root / "WorldRal/LOGO/LOGO.DAT", game / "LOGO/LOGO.DAT")
        # The fixture omits SPLIT.EXE so a successful run proves it stopped at the request.
        run = run_opening_checkpoint(runner, game, "2.5", timeout=90)
        if run.returncode != 0 or run.stdout.count("\nchild_entry=") != 2:
            raise ValueError(f"unexpected result at SPLIT EXEC:\n{run.stdout}{run.stderr}")
        lines = iter(run.stdout.splitlines())
        expected = (
            r"fade_exit_at=\w+:\w+ ah=4c al=0",
            r"parent_restored_after_fade=1000:0a19",
            r"parent_exec_after_fade_cf=0",
            r"rally_video_after_fade_at=1000:0ed2",
            r"rally_video_after_fade=13",
            r"parent_fade_status_at=1000:0aa4",
            r"parent_fade_status=ah=0 al=0 cf=0",
            r"exec_at=1000:0a17",
            r"exec_ax=4b00",
            r"exec_state=8",
            re.escape(r"exec_path=C:\WorldRal\logo\split.exe"),
        )
        for event in expected:
            if not any(re.fullmatch(event, line) for line in lines):
                raise ValueError(f"missing or out-of-order FADE handoff event {event}:\n{run.stdout}")

    print("PASS 2.5: FADE returned status 0, and RALLY set VGA 13h and requested LOGO/SPLIT.EXE")


def split_fixture(game_root, directory):
    game = fade_logo_fixture(game_root, directory)
    for name in (
        "WorldRal/LOGO/LOGO.DAT", "WorldRal/LOGO/SPLIT.EXE", "wrf/LOGO/SPLIT.RAW",
        "wrf/DATA/FONT8X82.COD", "wrf/DATA/FONT8X16.COD", "wrf/DATA/FON16X16.COD",
        "wrf/DATA/SPD16X16.COD", "wrf/DATA/FNT32X32.COD",
    ):
        destination = Path(directory) / name
        destination.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(game_root / name, destination)
    return game


def verify_split_return(runner, game_root):
    with TemporaryDirectory(prefix="wrf-runner-") as directory:
        game = split_fixture(game_root, directory)
        # No BIGI.EXE is present, so the runner must stop at RALLY's request.
        run = run_opening_checkpoint(runner, game, "2.6", timeout=105)
        image = (Path(directory) / "wrf/LOGO/SPLIT.RAW").read_bytes()
        if run.returncode != 0 or run.stdout.count("\nchild_entry=") != 3:
            raise ValueError(f"unexpected result at BIGI EXEC:\n{run.stdout}{run.stderr}")
        if check_image_reads(run.stdout, image, prefix="split") != len(image):
            raise ValueError("SPLIT did not read the complete SPLIT.RAW file")
        lines = iter(run.stdout.splitlines())
        expected = (
            r"exec_state=8",
            r"le_object=1 base=\w+ entry_offset=67b",
            r"le_fixup=789 target=7d4 value=\w+",
            r"le_jump=opcode=e9 rel32=21b19",
            r"le_next=\w+:\w+ object_offset=22199",
            r"split_open=path=wrf/LOGO/SPLIT\.RAW",
            rf"split_frame=width=320 height=200 pixels={byte_hash(image[800:]):x} palette=\w+",
            r"split_exit_at=\w+:\w+ ah=4c al=0",
            r"split_timer_irqs=[1-9][0-9]*",
            r"parent_restored_after_split=1000:0a19",
            r"parent_split_status_at=1000:0aa4",
            r"parent_split_status=ah=0 al=0 cf=0",
            r"exec_at=1000:0a17",
            r"exec_ax=4b00",
            r"exec_state=5",
            re.escape(r"exec_path=C:\WorldRal\bigi\bigi.exe"),
        )
        for event in expected:
            if not any(re.fullmatch(event, line) for line in lines):
                raise ValueError(f"missing or out-of-order SPLIT event {event}:\n{run.stdout}")

    print("PASS 2.6: executed SPLIT's 32-bit entry, matched all 64000 VGA pixels, and captured BIGI EXEC")


def bigi_fixture(game_root, directory):
    game = split_fixture(game_root, directory)
    destination = game / "BIGI"
    destination.mkdir()
    shutil.copyfile(game_root / "WorldRal/BIGI/BIGI.EXE", destination / "BIGI.EXE")
    assets = Path(directory) / "wrf/BIGI"
    assets.mkdir()
    names = (
        "INTROP1.PAR", "INTROP2.PAR", "INTROP3.RAW", "INTROBCK.RAW", "BI_BG1.RAW", "TITLE.RAW",
        "ASIZ1.PAR", "ASIZ2.PAR", "ASIZ3.PAR", "ASIZ4.PAR", "ASIZ5.PAR", "ASIZ6.PAR", "ASIZ7.PAR",
        "ASIZ9.RAW", "KOSHF.PAR", "MATF.PAR", "SMILSZ1.PAR", "SMILSZ2.PAR",
    )
    for name in names:
        shutil.copyfile(game_root / "wrf/BIGI" / name, assets / name)
    return game


def verify_bigi_prepare(runner, game_root):
    with TemporaryDirectory(prefix="wrf-runner-") as directory:
        game = bigi_fixture(game_root, directory)
        # Deliberately leave out TRACK19.WAV to distinguish a request from a file open.
        run = run_opening_checkpoint(runner, game, "2.7", timeout=105)
        if run.returncode != 0 or run.stdout.count("\nchild_entry=") != 4 or "bigi_wav_open=" in run.stdout:
            raise ValueError(f"BIGI did not stop at the WAV request:\n{run.stdout}{run.stderr}")
        lines = iter(run.stdout.splitlines())
        expected = (
            r"exec_state=5",
            r"le_object=1 base=\w+ entry_offset=343",
            r"le_fixup=451 target=49c value=\w+",
            r"le_jump=opcode=e9 rel32=2282d",
            r"le_next=\w+:\w+ object_offset=22b75",
            r"bigi_read=path=wrf/BIGI/INTROBCK\.RAW .*",
            r"bigi_read=path=wrf/BIGI/TITLE\.RAW .*",
            re.escape(r"bigi_wav_request=path=C:\wrf\MUSIC\TRACK19.WAV"),
        )
        for event in expected:
            if not any(re.fullmatch(event, line) for line in lines):
                raise ValueError(f"missing or out-of-order BIGI event {event}:\n{run.stdout}")
        for name in ("INTROBCK.RAW", "TITLE.RAW"):
            path = f"wrf/BIGI/{name}"
            image = (Path(directory) / path).read_bytes()
            if check_image_reads(run.stdout, image, "bigi", path=path) != len(image):
                raise ValueError(f"BIGI did not read all of {path}")

    print("PASS 2.7: executed BIGI's 32-bit entry, checked both images, and stopped at the TRACK19.WAV request")


def expected_mono_pcm(wav_path, rate, count):
    with wave.open(str(wav_path), "rb") as wav:
        if (wav.getnchannels(), wav.getsampwidth(), wav.getframerate()) != (2, 2, 44100):
            raise ValueError("expected 44.1 kHz stereo PCM16 source audio")
        frames = wav.readframes((count - 1) * 44100 // rate + 1)
    expected = bytearray()
    for i in range(count):
        left, right = struct.unpack_from("<hh", frames, i * 44100 // rate * 4)
        scaled = (left + right) * 255
        mixed = abs(scaled) // 1024
        if scaled < 0:
            mixed = -mixed
        expected.append(max(0, min(255, 128 + (mixed >> 8))))
    return expected


def copy_bigi_wav(game_root, directory):
    wav = Path(directory) / "wrf/MUSIC/TRACK19.WAV"
    wav.parent.mkdir()
    shutil.copyfile(game_root / "wrf/MUSIC/TRACK19.WAV", wav)
    return wav


def check_bigi_output(trace, wav):
    frames = re.findall(r"^bigi_frame=width=320 height=200 pixels=(\w+) palette=\w+$",
                        trace, re.MULTILINE)
    if len(set(frames)) != 2:
        raise ValueError("BIGI did not write two distinct frames to VGA memory")
    dma = re.search(
        r"^bigi_dma=channel=1 address=([0-9a-f]+) ring=16384 rate=22222 transferred=(\d+)"
        r" speaker_bytes=(\d+) count_reads=(\d+) sample_bytes=1024 sample_hash=([0-9a-f]+) stopped=1$",
        trace, re.MULTILINE,
    )
    if not dma:
        raise ValueError("missing Sound Blaster DMA transfer and stop evidence")
    address, transferred, enabled, count_reads, sample = dma.groups()
    if ((int(address, 16) & 0xffff) + 16384 > 0x10000
            or not 1024 <= int(enabled) <= int(transferred)
            or not int(count_reads)
            or int(sample, 16) != byte_hash(expected_mono_pcm(wav, 22222, 1024))):
        raise ValueError(f"DMA position or PCM does not match the WAV: {dma[0]}")
    return frames, transferred, sample


def verify_bigi_return(runner, game_root):
    with TemporaryDirectory(prefix="wrf-runner-") as directory:
        game = bigi_fixture(game_root, directory)
        wav = copy_bigi_wav(game_root, directory)
        # START.EXE stays absent. The final EXEC must be captured before loading it.
        run = run_opening_checkpoint(runner, game, "2.8", timeout=105)
        if run.returncode != 0 or run.stdout.count("\nchild_entry=") != 4:
            raise ValueError(f"unexpected result at START EXEC:\n{run.stdout}{run.stderr}")
        expected = (
            re.escape(r"bigi_wav_request=path=C:\wrf\MUSIC\TRACK19.WAV"),
            r"bigi_wav_open=path=wrf/MUSIC/TRACK19\.WAV",
            r"bigi_read=path=wrf/MUSIC/TRACK19\.WAV .*",
            r"bigi_exit_at=\w+:\w+ ah=4c al=0",
            r"bigi_dma=channel=1 .*",
            r"parent_restored_after_bigi=1000:0a19",
            r"parent_bigi_status_at=1000:0aa4",
            r"parent_bigi_status=ah=0 al=0 cf=0",
            r"exec_at=1000:0a17",
            r"exec_ax=4b00",
            r"exec_state=1",
            re.escape(r"exec_path=C:\WorldRal\start\start.exe"),
        )
        lines = iter(run.stdout.splitlines())
        for event in expected:
            if not any(re.fullmatch(event, line) for line in lines):
                raise ValueError(f"missing or out-of-order BIGI event {event}:\n{run.stdout}")
        frames, transferred, sample = check_bigi_output(run.stdout, wav)

    print(f"BIGI VGA frames {', '.join(frames)}. DMA read {transferred} bytes, sample hash {sample}.")
    print("PASS 2.8: verified BIGI's VGA frames, real WAV samples on DMA 1, and the request to open START")


def check_event_order(trace, *events):
    lines = iter(trace.splitlines())
    for event in events:
        if not any(re.fullmatch(event, line) for line in lines):
            raise ValueError(f"missing or out-of-order event {event}:\n{trace}")


def verify_start_checkpoint(runner, game_root, step):
    with TemporaryDirectory(prefix="wrf-runner-") as directory:
        root = Path(directory)
        game = bigi_fixture(game_root, directory)
        wav = copy_bigi_wav(game_root, directory)
        background = "wrf/START/BG_LOGO.RAW"
        samples = "wrf/SPL/EXTRA.MOD"
        for name in ("WorldRal/START/START.EXE", background, samples):
            destination = root / name
            destination.parent.mkdir(parents=True)
            shutil.copyfile(game_root / name, destination)
        run = run_opening_checkpoint(runner, game, step, timeout=120)
        trace = run.stdout
        if run.returncode or trace.count("\nchild_entry=") != 5 or "\nstart_exit_" in trace:
            raise ValueError(f"START failed or exited before its checkpoint:\n{trace}{run.stderr}")
        check_event_order(
            trace,
            re.escape(r"exec_path=C:\WorldRal\start\start.exe"),
            r"child_entry_relative=0000:005e",
            r"child_opcode=fc",
            r"le_object=1 base=\w+ entry_offset=708",
            r"le_fixup=816 target=861 value=\w+",
            r"le_entry=\w+:\w+ cs_base=\w+ cr0=1 code_bits=32",
            r"le_jump=opcode=e9 rel32=2286c",
            r"le_next=\w+:\w+ object_offset=22f79",
            r"start_open=path=WorldRal/SETUP/SETUP\.CFG",
            r"start_open=path=wrf/START/BG_LOGO\.RAW",
            r"start_open=path=wrf/SPL/EXTRA\.MOD",
            r"start_menu_frame=.*",
        )
        image = (root / background).read_bytes()
        if check_image_reads(trace, image, "start", path=background) != len(image):
            raise ValueError("START did not read the complete BG_LOGO.RAW file")
        audio = (root / samples).read_bytes()
        config_path = "WorldRal/SETUP/SETUP.CFG"
        config = (root / config_path).read_bytes()
        if (check_image_reads(trace, audio, "start", path=samples) != len(audio)
                or check_image_reads(trace, config, "start", path=config_path) != len(config)):
            raise ValueError("START did not read all of EXTRA.MOD and SETUP.CFG")
        frame = re.search(
            r"^start_menu_frame=width=320 height=200 blit_return=2494f background_rows=120 "
            r"background=(\w+) pixels=(\w+) palette=(\w+)$", trace, re.MULTILINE
        )
        if not frame:
            raise ValueError(f"missing VGA menu frame:\n{trace}")
        top, pixels, palette = (int(value, 16) for value in frame.groups())
        if (top != byte_hash(image[800:800 + 120 * 320]) or pixels == byte_hash(image[800:])
                or palette != byte_hash(component >> 2 for component in image[32:800])):
            raise ValueError(f"the VGA menu does not match the expected background, text or palette: {frame[0]}")

        if step == "2.9":
            if "\nstart_idle=" in trace or trace.splitlines()[-1] != "start_checkpoint=menu object_offset=2494f":
                raise ValueError(f"2.9 did not stop after the menu blit:\n{trace}")
        else:
            idle = re.findall(
                r"^start_idle=round=(\d+) poll=24e4b back_edge=23206 next=231e1 scan=0 "
                r"timer_irqs=(\d+) demo_remaining=(\d+)$", trace[frame.end():], re.MULTILINE
            )
            if len(idle) != 2:
                raise ValueError(f"expected two complete guest menu iterations:\n{trace}")
            first, second = (tuple(map(int, row)) for row in idle)
            if (first[0] != 1 or second[0] != 2 or not 0 < first[1] < second[1]
                    or not 0 < second[2] < first[2]
                    or trace.splitlines()[-1] != "start_checkpoint=idle object_offset=231e1"):
                raise ValueError(f"guest did not loop while ticking down toward the demo:\n{trace}")

        if step == "2.11":
            states = re.findall(r"^exec_state=(\w+)$", trace, re.MULTILINE)
            if states != ["2", "a", "8", "5", "1"]:
                raise ValueError(f"unexpected RALLY stage sequence: {states}")
            split = (root / "wrf/LOGO/SPLIT.RAW").read_bytes()
            check_event_order(
                trace,
                r"setup_exit_at=\w+:\w+ ah=4c al=0",
                r"parent_child_status=ah=0 al=0 cf=0",
                r"logo_frame=record=0 .*",
                r"logo_frame=record=4544 .*",
                r"fade_exit_at=\w+:\w+ ah=4c al=0",
                r"parent_fade_status=ah=0 al=0 cf=0",
                rf"split_frame=width=320 height=200 pixels={byte_hash(split[800:]):x} palette=\w+",
                r"split_exit_at=\w+:\w+ ah=4c al=0",
                r"parent_split_status=ah=0 al=0 cf=0",
                r"bigi_frame=.*",
                r"bigi_exit_at=\w+:\w+ ah=4c al=0",
                r"bigi_dma=channel=1 .*",
                r"parent_bigi_status=ah=0 al=0 cf=0",
                r"start_menu_frame=.*",
                r"start_checkpoint=idle object_offset=231e1",
            )
            _, transferred, sample = check_bigi_output(trace, wav)
            print(f"RALLY stages 2 → 10 → 8 → 5 → 1. BIGI DMA read {transferred} bytes, sample hash {sample}.")
    checkpoint = "stopped after the blit" if step == "2.9" else "two idle loops before demo"
    print(f"PASS {step}: VGA menu {pixels:08x}; {checkpoint}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--game-root", type=Path, default=PROJECT_ROOT)
    parser.add_argument("--runner", type=Path, default=PROJECT_ROOT / "build" / "wrf-runner")
    checks = {
        "1.1": verify_first_jump,
        "1.2": verify_roots,
        "1.3": verify_setup_dispatch,
        "1.4": verify_setup_exec,
        "1.5": verify_setup_entry,
        "1.6": verify_protected_instruction,
        "1.7": verify_le_jump,
        "1.8": verify_setup_config,
        "1.9": verify_setup_return,
        "2.1": verify_fade_entry,
        "2.2": verify_fade_unpack,
        "2.3": verify_fade_logo_read,
        "2.4": verify_fade_logo_frames,
        "2.5": verify_fade_return,
        "2.6": verify_split_return,
        "2.7": verify_bigi_prepare,
        "2.8": verify_bigi_return,
        "2.9": lambda runner, root: verify_start_checkpoint(runner, root, "2.9"),
        "2.10": lambda runner, root: verify_start_checkpoint(runner, root, "2.10"),
        "2.11": lambda runner, root: verify_start_checkpoint(runner, root, "2.11"),
    }
    parser.add_argument("--step", choices=checks, default="1.1")
    args = parser.parse_args()
    try:
        checks[args.step](args.runner.resolve(), args.game_root.resolve())
    except subprocess.CalledProcessError as error:
        parser.exit(1, f"runner failed with exit code {error.returncode}: {error.stderr}")
    except (OSError, ValueError, subprocess.TimeoutExpired) as error:
        parser.exit(1, f"verification failed: {error}\n")


if __name__ == "__main__":
    main()
