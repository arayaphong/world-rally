#pragma once

namespace scotland {
struct Vertex { int x, y, z; };
struct Wall { int color, texture; Vertex v[4]; };
#include "road_walls.inc"
}
