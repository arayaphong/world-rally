#pragma once

namespace road {
struct Vertex { int x, y, z; };
struct Wall { int color, texture; Vertex v[4]; int mode; };
}
