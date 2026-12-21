#pragma once

#include <algorithm>
#include <chrono>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <functional>
#include <iomanip>
#include <iostream>
#include <memory>
#include <regex>
#include <set>
#include <sstream>
#include <string>
#include <utility>
#include <vector>


template <typename T>
inline std::ostream& operator<<(std::ostream& os, const std::vector<T>& vec) {
  os << "[";
  for (size_t i = 0; i < vec.size(); ++i) {
    if (i > 0) os << ", ";
    os << vec[i];
  }
  os << "]";
  return os;
}

namespace tests {

namespace fs = std::filesystem;

// Global test runner configuration
struct TestConfig {
  bool regen = false;
  std::string filter;
  std::string glob_override;
  bool verbose = false;
  bool color = true;

  static TestConfig& instance() {
    static TestConfig cfg;
    return cfg;
  }
};

// Exception for fatal test assertions (ASSERT_*)
class TestFatalException : public std::exception {
 public:
  const char* what() const noexcept override { return "Test assertion failed (fatal)"; }
};

// Test Context for recording failures and running nested subtests
class TestContext {
 public:
  explicit TestContext(std::string name, TestContext* parent = nullptr)
      : name_(std::move(name)), parent_(parent) {}

  const std::string& name() const { return name_; }
  bool failed() const { return failed_; }
  const std::vector<std::string>& errors() const { return errors_; }

  void add_error(const std::string& err, const char* file, int line) {
    failed_ = true;
    std::stringstream ss;
    ss << file << ":" << line << ": " << err;
    errors_.push_back(ss.str());
    if (parent_) {
      parent_->failed_ = true;
    }
  }

  void log(const std::string& msg) {
    if (TestConfig::instance().verbose) {
      std::cout << "        [INFO] " << msg << "\n";
    }
  }

  void run(const std::string& sub_name, std::function<void(TestContext&)> sub_fn) {
    std::string full_name = name_ + "/" + sub_name;
    TestContext sub_ctx(full_name, this);
    try {
      sub_fn(sub_ctx);
    } catch (const TestFatalException&) {
      // Subtest aborted on fatal assert
    } catch (const std::exception& e) {
      sub_ctx.add_error(std::string("Unhandled exception: ") + e.what(), __FILE__, __LINE__);
    } catch (...) {
      sub_ctx.add_error("Unhandled unknown exception", __FILE__, __LINE__);
    }

    if (sub_ctx.failed()) {
      failed_ = true;
      for (const auto& err : sub_ctx.errors()) {
        errors_.push_back(err);
      }
    }
  }

 private:
  std::string name_;
  TestContext* parent_ = nullptr;
  bool failed_ = false;
  std::vector<std::string> errors_;
};

// Test case registration
using TestFunc = std::function<void(TestContext&)>;

struct TestCase {
  std::string suite;
  std::string name;
  TestFunc fn;
  std::string file;
  int line;

  std::string full_name() const {
    return suite + "." + name;
  }
};

class TestRegistry {
 public:
  static TestRegistry& instance() {
    static TestRegistry reg;
    return reg;
  }

  void register_test(const std::string& suite, const std::string& name, TestFunc fn, const char* file, int line) {
    tests_.push_back({suite, name, std::move(fn), file, line});
  }

  const std::vector<TestCase>& tests() const { return tests_; }

 private:
  std::vector<TestCase> tests_;
};

struct TestRegistrar {
  TestRegistrar(const std::string& suite, const std::string& name, TestFunc fn, const char* file, int line) {
    TestRegistry::instance().register_test(suite, name, std::move(fn), file, line);
  }
};

#define TEST_CONCAT_INNER(a, b) a##b
#define TEST_CONCAT(a, b) TEST_CONCAT_INNER(a, b)

#define TEST(suite, name) \
  void test_fn_##suite##_##name(::tests::TestContext& ctx); \
  static ::tests::TestRegistrar registrar_##suite##_##name( \
      #suite, #name, test_fn_##suite##_##name, __FILE__, __LINE__); \
  void test_fn_##suite##_##name(::tests::TestContext& ctx)

// Assertion macros
#define EXPECT_TRUE(cond) \
  do { \
    if (!(cond)) { \
      ctx.add_error(std::string("EXPECT_TRUE failed: ") + #cond, __FILE__, __LINE__); \
    } \
  } while (0)

#define EXPECT_FALSE(cond) \
  do { \
    if (cond) { \
      ctx.add_error(std::string("EXPECT_FALSE failed: ") + #cond, __FILE__, __LINE__); \
    } \
  } while (0)

#define EXPECT_EQ(val1, val2) \
  do { \
    auto _v1 = (val1); \
    auto _v2 = (val2); \
    if (!(_v1 == _v2)) { \
      std::stringstream _ss; \
      _ss << "EXPECT_EQ failed (" << #val1 << " == " << #val2 << "): \n" \
          << "  Expected: " << _v2 << "\n" \
          << "  Actual:   " << _v1; \
      ctx.add_error(_ss.str(), __FILE__, __LINE__); \
    } \
  } while (0)

#define EXPECT_NE(val1, val2) \
  do { \
    auto _v1 = (val1); \
    auto _v2 = (val2); \
    if (_v1 == _v2) { \
      std::stringstream _ss; \
      _ss << "EXPECT_NE failed (" << #val1 << " != " << #val2 << "): both values are " << _v1; \
      ctx.add_error(_ss.str(), __FILE__, __LINE__); \
    } \
  } while (0)

#define ASSERT_TRUE(cond) \
  do { \
    if (!(cond)) { \
      ctx.add_error(std::string("ASSERT_TRUE failed: ") + #cond, __FILE__, __LINE__); \
      throw ::tests::TestFatalException(); \
    } \
  } while (0)

#define ASSERT_FALSE(cond) \
  do { \
    if (cond) { \
      ctx.add_error(std::string("ASSERT_FALSE failed: ") + #cond, __FILE__, __LINE__); \
      throw ::tests::TestFatalException(); \
    } \
  } while (0)

#define ASSERT_EQ(val1, val2) \
  do { \
    auto _v1 = (val1); \
    auto _v2 = (val2); \
    if (!(_v1 == _v2)) { \
      std::stringstream _ss; \
      _ss << "ASSERT_EQ failed (" << #val1 << " == " << #val2 << "): \n" \
          << "  Expected: " << _v2 << "\n" \
          << "  Actual:   " << _v1; \
      ctx.add_error(_ss.str(), __FILE__, __LINE__); \
      throw ::tests::TestFatalException(); \
    } \
  } while (0)


inline std::regex pattern_to_regex(const std::string& pattern) {
  std::string regex_str;
  for (size_t i = 0; i < pattern.size(); ++i) {
    char c = pattern[i];
    if (c == '*') {
      regex_str += ".*";
    } else if (c == '?') {
      regex_str += ".";
    } else if (c == '.' || c == '+' || c == '(' || c == ')' || c == '[' || c == ']' ||
               c == '{' || c == '}' || c == '^' || c == '$' || c == '|' || c == '\\') {
      regex_str += '\\';
      regex_str += c;
    } else {
      regex_str += c;
    }
  }
  return std::regex("^" + regex_str + "$");
}

} // namespace tests
