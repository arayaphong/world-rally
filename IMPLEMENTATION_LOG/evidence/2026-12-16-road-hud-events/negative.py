"""Exercise semantic checks with in-memory corruptions after file integrity verification."""
from unittest.mock import patch
import verify_hud as hud


def probe(case, name, reason, mutate):
    real = hud.indexed

    def changed(folder, report, shot):
        v = real(folder,report,shot)
        if shot != name:
            return v
        bad = bytearray(v)
        mutate(bad,folder)
        return bytes(bad)

    try:
        with patch.object(hud, "indexed", changed):
            hud.validate_case(hud.REFERENCE / ("00-"+case),case,hud.glyphs(),[],[],[],[])
    except ValueError as exc:
        if reason not in str(exc):
            raise
        print("rejected", case, name, reason)
        return
    raise AssertionError(("accepted",case,name,reason))


def replace(source, x, y, w, h):
    def mutate(v, folder):
        ref = hud.picture(folder, source)
        for i in range(y,y+h):
            at = 320*i + x
            v[at:at+w] = ref[at:at+w]
    return mutate


if __name__ == "__main__":
    probe("straight","8","lights",replace("3",96,88,128,25))
    probe("straight","7","pickup",replace("6",150,9,20,20))
    probe("boost","f","use",replace("e",150,9,20,20))
    probe("turn","k","pause selection",replace("m",120,90,75,44))
    probe("straight","y","speed",replace("x",248,176,48,16))
    probe("shield","d","clocks",replace("c",4,16,64,8))
    probe("straight","y","impact",replace("x",0,191,320,9))
