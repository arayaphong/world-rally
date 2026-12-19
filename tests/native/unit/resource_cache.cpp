#include "require.h"
#include "resource_cache.h"

int main()
{
    ResourceCache cache;
    cache.insert("a", {1});
    cache.insert("b", {2});
    require(cache.find("a") != nullptr, "cache hit");
    cache.insert("c", ResourceCache::Bytes(ResourceCache::byte_limit - 1));
    require(!cache.find("b") && cache.find("a") && cache.size_bytes() == ResourceCache::byte_limit,
            "evict least recently used file at byte limit");
    cache.insert("c", {3});
    require(cache.size_bytes() == 2, "account for replacement");
    cache.erase("c");
    for (std::size_t i = 0; i < ResourceCache::entry_limit; ++i)
        cache.insert(std::to_string(i), {});
    require(!cache.find("a") && cache.find("0") && cache.size_bytes() == 0,
            "empty files count toward entry limit");
}
