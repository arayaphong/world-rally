#include "json_reader.h"
#include <charconv>
#include <cmath>
#include <stdexcept>
#include <string>
#include <system_error>

namespace wrf {

int JsonReader::integer(int lowest, int highest)
{
    skip_blanks();
    const std::string_view rest = text_.substr(at_);
    int number{};
    const auto [end, error] = std::from_chars(rest.data(), rest.data() + rest.size(), number);
    if (error == std::errc::invalid_argument) fail("a whole number should be here");
    if (error != std::errc{} || number < lowest || number > highest)
        fail(std::format("a number is not between {} and {}", lowest, highest));
    const std::string_view digits = rest.substr(rest.front() == '-');
    if (digits.front() == '0' && digits.data() + 1 != end) fail("a number starts with 0");
    at_ += static_cast<std::size_t>(end - rest.data());
    return number;
}

bool JsonReader::boolean()
{
    skip_blanks();
    for (const bool value : {false, true}) {
        const std::string_view word = value ? "true" : "false";
        if (text_.substr(at_).starts_with(word)) {
            at_ += word.size();
            return value;
        }
    }
    fail("true or false should be here");
}

double JsonReader::number()
{
    skip_blanks();
    const std::string_view rest = text_.substr(at_);
    double number{};
    const auto [end, error] = std::from_chars(rest.data(), rest.data() + rest.size(), number);
    if (error != std::errc{} || !std::isfinite(number)) fail("a number should be here");
    at_ += static_cast<std::size_t>(end - rest.data());
    return number;
}

void JsonReader::skip()
{
    // Without recursion, so that a damaged file cannot use up the stack.
    std::string open;
    do {
        skip_blanks();
        const char mark = at_ < text_.size() ? text_[at_] : '\0';
        if (mark == '{' || mark == '[') {
            ++at_;
            open += mark == '{' ? '}' : ']';
            if (!take(open.back())) {
                if (mark == '{') name(), expect(':');
                continue;
            }
            open.pop_back();
        } else if (mark == '"') name();
        else if (mark == 't' || mark == 'f') boolean();
        else number();
        while (!open.empty()) {
            if (take(',')) {
                if (open.back() == '}') name(), expect(':');
                break;
            }
            expect(open.back());
            open.pop_back();
        }
    } while (!open.empty());
}

void JsonReader::finish()
{
    skip_blanks();
    if (at_ != text_.size()) fail("the file goes on after its end");
}

void JsonReader::fail(std::string_view problem) const
{
    const auto line = 1 + std::ranges::count(text_.substr(0, at_), '\n');
    throw std::runtime_error(std::format("line {}: {}", line, problem));
}

std::string_view JsonReader::name()
{
    expect('"');
    const std::size_t start = at_;
    at_ = std::min(text_.find_first_of("\"\\\n", at_), text_.size());
    if (at_ == text_.size() || text_[at_] != '"') fail("a name does not end, or has a character that this game does not read");
    return text_.substr(start, at_++ - start);
}

void JsonReader::skip_blanks() { at_ = std::min(text_.find_first_not_of(" \t\r\n", at_), text_.size()); }

bool JsonReader::take(char mark)
{
    skip_blanks();
    if (at_ == text_.size() || text_[at_] != mark) return false;
    ++at_;
    return true;
}

void JsonReader::expect(char mark)
{
    if (!take(mark)) fail(std::format("'{}' should be here", mark));
}

}  // namespace wrf
