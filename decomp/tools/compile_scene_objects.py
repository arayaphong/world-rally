"""Compile the freestanding i386 objects linked into DOS scene images."""

import subprocess

from build_rally import CC_FLAGS, SOURCE


def compile_scene_objects(work, sources, cppflags, prune):
    objects = []
    for name in sources:
        obj = work / (name + ".o")
        flags = cppflags.get(name, ())
        roots = prune.get(name, ())
        if name.endswith(".S") and not flags:
            command = ["as", "--32", "-o", obj, SOURCE / name]
        else:
            sections = ("-ffunction-sections", "-fdata-sections") if roots else ()
            command = ["gcc", "-m32", *CC_FLAGS[1:], "-fno-jump-tables", "-fno-tree-switch-conversion",
                       *flags, *sections, "-c", SOURCE / name, "-o", obj]
        subprocess.run(command, check=True)
        if roots:
            pruned = work / (name + ".used.o")
            subprocess.run(["ld", "-m", "elf_i386", "-r", "--gc-sections",
                            *[f"--undefined={symbol}" for symbol in roots], "-o", pruned, obj], check=True)
            obj = pruned
        objects.append(obj)
    return objects
