"""Read and validate the runner's synchronized VGA and DMA captures."""

from hashlib import sha256
import re
import struct

from check_split_game import RGB_HEADER

PIXELS = 320 * 200
VIDEO_HEADER = struct.Struct("<QQQ")
VIDEO_PLANE_SIZE = PIXELS + 768


def decode_rgb(plane, mask):
    palette = bytes((channel << 2) | (channel >> 4) for channel in plane[PIXELS:])
    colors = [palette[index:index + 3] for index in range(0, len(palette), 3)]
    return b"".join(colors[pixel & mask] for pixel in plane[:PIXELS])


def full_timing(trace, video, audio, *, scene, minimum_samples, minimum_frames):
    end = re.search(rf"^{scene}_video_end=tick=(\d+) samples=(\d+)$", trace, re.MULTILINE)
    if end is None:
        raise ValueError("missing scene video clock and full PCM end marker")
    end_tick, samples = map(int, end.groups())
    pcm = audio.read_bytes()
    if len(pcm) != samples or samples < minimum_samples:
        raise ValueError("scene did not capture a full natural PCM stream")

    frames = []
    digest = sha256()
    with video.open("rb") as capture:
        while header := capture.read(VIDEO_HEADER.size):
            tick, audio_position, mask = VIDEO_HEADER.unpack(header)
            plane = capture.read(VIDEO_PLANE_SIZE)
            if (len(plane) != VIDEO_PLANE_SIZE or tick > end_tick or audio_position > samples or mask > 255
                    or (frames and (tick <= frames[-1][0] or audio_position < frames[-1][1]))):
                raise ValueError(f"invalid frame data or clock at {tick} in {video}")
            frames.append((tick, audio_position, mask, sha256(plane).hexdigest()))
            digest.update(header)
            digest.update(plane)
    if len(frames) < minimum_frames:
        raise ValueError("expected changing VGA frames throughout the scene")
    rgb = decode_rgb(plane, mask)
    video.with_name(f"{scene}-final.ppm").write_bytes(RGB_HEADER + rgb)
    edges = video.with_suffix(".csv")
    with edges.open("w") as timeline:
        timeline.write("guest_tick,speaker_sample,pixel_mask,vga_sha256\n")
        for tick, audio_position, mask, frame_hash in frames:
            timeline.write(f"{tick},{audio_position},{mask},{frame_hash}\n")
    return {"frames": len(frames), "first_tick": frames[0][0], "last_tick": frames[-1][0],
            "end_tick": end_tick, "video_sha256": digest.hexdigest(),
            "last_frame_rgb_sha256": sha256(rgb).hexdigest(),
            "pcm_samples": samples, "pcm_sha256": sha256(pcm).hexdigest()}
