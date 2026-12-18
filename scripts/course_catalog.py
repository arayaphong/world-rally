"""Read the asset columns of the native course table for packaging."""
import csv
from pathlib import Path
from typing import NamedTuple


class CourseAssets(NamedTuple):
    level: str
    objects: int
    textures: int
    music: int
    background: str


def read_courses():
    source = Path(__file__).resolve().parents[1] / "src/scenes/common/courses.def"
    courses = []
    for number, line in enumerate(source.read_text(encoding="ascii").splitlines(), 1):
        line = line.strip()
        if not line or line.startswith("//"):
            continue
        args = line.removeprefix("WRF_COURSE(").removesuffix(")")
        fields = next(csv.reader([args], skipinitialspace=True, strict=True))
        if line != f"WRF_COURSE({args})" or len(fields) != 16:
            raise ValueError(f"{source}:{number}: invalid course entry")
        level, objects, textures, music, background = fields[1:6]
        cup, stage = divmod(len(courses), 4)
        if level != f"{cup}{stage}":
            raise ValueError(f"{source}:{number}: expected LEVEL{cup}{stage}, got LEVEL{level}")
        courses.append(CourseAssets(level, int(objects), int(textures), int(music), background))
    if len(courses) != 16:
        raise ValueError(f"{source}: expected four cups of four courses")
    return tuple(courses)


COURSES = read_courses()
