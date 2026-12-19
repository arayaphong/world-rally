#include "require.h"
#include "simd_blit.h"
#include <algorithm>
#include <array>
#include <cstdint>
#include <cstring>
#include <vector>

int main()
{
    /* Highway SIMD parity across all edge/tail lengths and unaligned offsets */
    const char* simd_name = wrf_simd_target_name();
    require(simd_name != nullptr && std::strlen(simd_name) > 0, "Highway SIMD target non-empty");

    std::array<uint32_t, 256> lut{};
    for (size_t i = 0; i < 256; ++i)
        lut[i] = uint32_t(0xff000000u | ((i * 3u & 0xffu) << 16) | ((i * 7u & 0xffu) << 8) | (i ^ 0x5au));

    const size_t lengths[] = {0, 1, 7, 15, 16, 17, 31, 32, 33, 63, 64, 65, 320, 64000};
    std::vector<uint8_t> src(64016), back(64016), dst_simd(64016), dst_ref(64016);
    std::vector<uint32_t> u32_simd(64016), u32_ref(64016);
    for (size_t i = 0; i < src.size(); ++i) {
        src[i] = (i % 5 == 0) ? 0u : uint8_t((i * 19u + 3u) & 0xffu);
        back[i] = uint8_t((i * 11u + 7u) & 0xffu);
    }

    for (size_t off : {size_t(0), size_t(1), size_t(3)}) {
        for (size_t len : lengths) {
            std::fill(dst_simd.begin(), dst_simd.end(), 0x2au);
            std::fill(dst_ref.begin(), dst_ref.end(), 0x2au);
            wrf_simd_blit_masked_u8(dst_simd.data() + off, src.data() + off, len);
            for (size_t i = 0; i < len; ++i)
                if (src[off + i] != 0) dst_ref[off + i] = src[off + i];
            require(std::memcmp(dst_simd.data(), dst_ref.data(), off + len + 4) == 0,
                    "wrf_simd_blit_masked_u8 scalar parity");

            std::fill(dst_simd.begin(), dst_simd.end(), 0u);
            std::fill(dst_ref.begin(), dst_ref.end(), 0u);
            wrf_simd_blend_sky_u8(dst_simd.data() + off, src.data() + off, back.data() + off, len);
            for (size_t i = 0; i < len; ++i)
                dst_ref[off + i] = src[off + i] ? src[off + i] : back[off + i];
            require(std::memcmp(dst_simd.data(), dst_ref.data(), off + len + 4) == 0,
                    "wrf_simd_blend_sky_u8 scalar parity");

            std::fill(u32_simd.begin(), u32_simd.end(), 0u);
            std::fill(u32_ref.begin(), u32_ref.end(), 0u);
            wrf_simd_palette_u8_to_u32(u32_simd.data() + off, back.data() + off, lut.data(), len);
            for (size_t i = 0; i < len; ++i)
                u32_ref[off + i] = lut[back[off + i]];
            require(std::memcmp(u32_simd.data(), u32_ref.data(), (off + len + 4) * sizeof(uint32_t)) == 0,
                    "wrf_simd_palette_u8_to_u32 scalar parity");
        }
    }
}
