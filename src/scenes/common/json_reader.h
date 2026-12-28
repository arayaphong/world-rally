#pragma once
#include <algorithm>
#include <array>
#include <cstddef>
#include <format>
#include <string_view>

namespace wrf {

// Reads the JSON files that scripts/course_json.py writes, from the first value to the last, without a copy
// in memory. It also reads what glTF files need. Every error names the line.
class JsonReader {
public:
    explicit JsonReader(std::string_view text) : text_(text) {}

    // Read an object. The function gets each name and must read the value that follows.
    template <class Read>
    void object(Read read)
    {
        expect('{');
        if (take('}')) return;
        do {
            const std::string_view key = name();
            expect(':');
            read(key);
        } while (take(','));
        expect('}');
    }

    // Read an object that has each of these names once, in any order, and no other. The function gets the
    // position of the name.
    template <std::size_t Count, class Read>
    void members(const std::array<std::string_view, Count>& names, Read read)
    {
        std::array<bool, Count> seen{};
        object([&](std::string_view key) {
            const auto at = static_cast<std::size_t>(std::ranges::find(names, key) - names.begin());
            if (at == Count || seen[at]) fail(std::format("\"{}\" does not belong here", key));
            seen[at] = true;
            read(at);
        });
        const auto missing = static_cast<std::size_t>(std::ranges::find(seen, false) - seen.begin());
        if (missing != Count) fail(std::format("\"{}\" is missing", names[missing]));
    }

    // Read an array. The function must read one value at each call.
    template <class Read>
    void array(Read read)
    {
        expect('[');
        if (take(']')) return;
        do read();
        while (take(','));
        expect(']');
    }

    template <std::size_t Count>
    std::array<int, Count> integers(int lowest, int highest)
    {
        std::array<int, Count> numbers{};
        std::size_t count = 0;
        array([&] {
            if (count == Count) fail("too many numbers");
            numbers[count++] = integer(lowest, highest);
        });
        if (count != Count) fail("too few numbers");
        return numbers;
    }

    int integer(int lowest, int highest);
    bool boolean();
    // Any number, also with a fraction.
    double number();
    // Without the special characters that begin with a backslash.
    std::string_view string() { return name(); }
    // Pass over a value of any kind.
    void skip();
    // Nothing may follow the last value.
    void finish();

    [[noreturn]] void fail(std::string_view problem) const;

private:
    std::string_view name();
    void skip_blanks();
    bool take(char mark);
    void expect(char mark);

    std::string_view text_;
    std::size_t at_{};
};

}  // namespace wrf
