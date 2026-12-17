"""Summarize game frame counters and displayed RGB updates from a measured --play run."""
from pathlib import Path
import argparse
import json


def read_rows(data):
    rows = []
    for line in data.splitlines():
        if line.startswith(b"survey_fps "):
            row = dict(token.split("=", 1) for token in line.decode().split()[1:])
            rows.append({key: (value if key in ("scene", "part") else float(value)) for key, value in row.items()})
    return rows


def summarize(rows):
    if not rows:
        return None
    total = sum(row['wall_ms'] for row in rows)
    def rate(key):
        return round(1000 * sum(row[key] for row in rows) / total, 2)
    return {'seconds': round(total/1000, 2), 'frames': int(sum(row['game_ticks'] for row in rows)),
            'game_hz': rate('game_ticks'), 'rgb_hz': rate('changed'),
            'refresh_hz': rate('refresh'), 'sleep_percent': round(rate('sleep_ms')/10, 1),
            'sim_seconds_per_wall_second': round(rate('sim_ms')/1000, 3)}


def report(folder):
    data = (folder / 'fps.trace').read_bytes()
    rows = read_rows(data)
    result = {}
    for scene in ('FADE','BIGI','START','INTRO2','BOINK','ROAD'):
        selected = [r for r in rows if r['scene']==scene]
        if scene in ('START','ROAD'):
            bounds = [(folder / (scene.lower() + f'-{mark}.offset')) for mark in ('begin','end')]
            if all(path.is_file() for path in bounds):
                begin, end = (int(path.read_text()) for path in bounds)
                selected = [r for r in read_rows(data[begin:end]) if r['scene']==scene]
            else:
                result[scene] = None  # This run stopped before the measured interval.
                continue
        elif scene == 'INTRO2':
            selected = [r for r in selected if r['part']=='driver' and not r['final']]
        elif scene in ('BIGI','BOINK'):
            active = [idx for idx,r in enumerate(selected) if r['game_ticks']]
            selected = selected[active[0]:active[-1]+1] if active else []
        result[scene] = summarize(selected)
        if scene == 'FADE' and result[scene]:
            # The FADE sampler counts retrace edges, not completed guest frames.
            result[scene].update(frames=None, game_hz=None)
    return result


if __name__=='__main__':
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('folder', type=Path)
    print(json.dumps(report(p.parse_args().folder), indent=2))
