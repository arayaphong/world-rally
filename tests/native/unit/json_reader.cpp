// The reader of the JSON files: what it takes, what it refuses, and that the error names the line.
#include "json_reader.h"
#include "fake_host.h"
#include "require.h"
#include <climits>
#include <random>
#include <string>
#include <vector>

using wrf::JsonReader;

namespace {
int number(const std::string& text)
{
    JsonReader json(text);
    const int value = json.integer(INT_MIN, INT_MAX);
    json.finish();
    return value;
}

// Read any value that the reader knows.
void walk(JsonReader& json, std::string_view text)
{
    if (text.starts_with('{')) json.object([&](std::string_view key) { walk(json, key.starts_with('a') ? "[" : key.starts_with('o') ? "{" : "0"); });
    else if (text.starts_with('[')) json.array([&] { json.integer(-9, 9); });
    else json.integer(-9, 9);
}
}  // namespace

int main()
{
    require(number("0") == 0 && number(" \t\r\n-12 ") == -12 && number("2147483647") == INT_MAX && number("-0") == 0, "whole numbers");
    for (const char* bad : {"", "-", "+1", "01", "-01", "1.5", "1e3", "2147483648", "99999999999999999999", "x", "1 2", "\"1\"", "true"})
        require(error_of<std::runtime_error>([&] { number(bad); }) != "no error", std::string("refuses the number ") + bad);
    require(error_of<std::runtime_error>([] { JsonReader("\n\n 7").integer(0, 6); }) == "line 3: a number is not between 0 and 6", "the line of an error");

    JsonReader flags("[true, false]");
    std::string seen;
    flags.array([&] { seen += flags.boolean() ? "yes " : "no "; });
    flags.finish();
    require(seen == "yes no ", "true and false");
    for (const char* bad : {"True", "tru", "1", ""}) require(error_of<std::runtime_error>([&] { JsonReader(bad).boolean(); }) != "no error", bad);

    for (const auto& [text, value] : {std::pair{"0.25", .25}, {" -3", -3.}, {"1e3", 1000.}, {"6.5E-1", .65}}) {
        JsonReader json(text);
        require(json.number() == value, text);
        json.finish();
    }
    for (const char* bad : {"", "x", "nan", "inf", "1e999", "\"1\""}) require(error_of<std::runtime_error>([&] { JsonReader(bad).number(); }) != "no error", bad);
    require(JsonReader(" \"near end\"").string() == "near end", "text");
    for (const char* any : {"1.5", "true", "\"a\"", "[]", "{}", R"([1, {"a": [], "b": {"c": "d"}}, [2, [false]]])"}) {
        const std::string text = std::string("[") + any + ", 7]";
        JsonReader json(text);
        bool first = true;
        json.array([&] {
            if (first) json.skip();
            else require(json.integer(0, 9) == 7, any);
            first = false;
        });
        json.finish();
    }
    for (const char* bad : {"", "[", "{", "[1", "[1,", "[1}", "{1}", R"({"a"})", R"({"a": })", R"({"a": 1])", "nothing", "\"a"})
        require(error_of<std::runtime_error>([&] { JsonReader(bad).skip(); }) != "no error", std::string("does not pass over ") + bad);

    JsonReader nested(R"({"b": [3, 4], "a": -1, "empty": {}, "none": []})");
    int a = 0;
    std::array<int, 2> b{};
    nested.members<4>({"a", "b", "empty", "none"}, [&](std::size_t member) {
        if (member == 0) a = nested.integer(-1, 0);
        else if (member == 1) b = nested.integers<2>(3, 4);
        else if (member == 2) nested.object([](std::string_view) { throw std::logic_error("an empty object has no names"); });
        else nested.array([] { throw std::logic_error("an empty array has no values"); });
    });
    nested.finish();
    require(a == -1 && b == std::array{3, 4}, "names in any order");
    for (const char* bad : {R"({"a": 1})", R"({"a": 1, "b": 2, "c": 3})", R"({"a": 1, "a": 1})", R"({"a": 1, "b": 2,})", R"({"a" 1, "b": 2})",
                            R"({a: 1, "b": 2})", R"({"a": 1 "b": 2})", R"({"\u0061": 1, "b": 2})", "{\"a\n\": 1}", R"({"a": 1, "b": 2)", "{\"a", "[1, 2]"})
        require(error_of<std::runtime_error>([&] {
            JsonReader json(bad);
            json.members<2>({"a", "b"}, [&](std::size_t) { json.integer(0, 9); });
        }) != "no error", std::string("refuses ") + bad);

    // Damage of every kind ends in an error or in a value, never outside the text.
    const std::string whole = R"({"o1": {"n": 1, "a": [1, 2, 3]}, "n": -4, "a2": [5], "o2": {}})";
    std::mt19937 random(5);
    int accepted = 0;
    for (int i = 0; i < 20000; ++i) {
        std::string text = whole;
        for (unsigned j = i ? 1 + random() % 3 : 0; j > 0; --j) text[random() % text.size()] = "{}[]:,\"\\ -019aon\n"[random() % 18];
        if (i % 4 == 1) text.resize(random() % text.size());
        const std::vector<char> exact(text.begin(), text.end()); // so that the sanitizer sees a step too far
        try {
            JsonReader json(std::string_view(exact.data(), exact.size()));
            walk(json, "{");
            json.finish();
            ++accepted;
        } catch (const std::runtime_error&) {
        }
    }
    require(accepted > 0 && accepted < 10000, "the damage matters");
    std::puts("Every JSON text is read or refused");
}
