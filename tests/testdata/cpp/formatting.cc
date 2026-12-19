
#include "bapel/core.h"
#include "bapel/region.h"
#include "formatting_private.h"

namespace modules::formatting {
int64_t test_formatting() {
  {
    bapel::ArenaRegion __arena_r("r", &bapel::global_region());
    bapel::Region* r = &__arena_r.region;
    {
      ::modules::bapel_core::StringBuilder sb =
          ::modules::bapel_core::inherents::StringBuilder::mk(r);
      ::modules::bapel_core::String s = "hello";
      ::modules::bapel_core::traits::Formatter<::modules::bapel_core::String>::
          template format<::modules::bapel_core::StringBuilder>(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_core::String>::mk(s),
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_core::StringBuilder>::mk(sb),
              "");
      ::modules::bapel_core::traits::
          Writer<::modules::bapel_core::StringBuilder>::write_char(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_core::StringBuilder>::mk(sb),
              ' ');
      int64_t n = static_cast<int64_t>(255);
      ::modules::bapel_core::traits::Formatter<int64_t>::template format<
          ::modules::bapel_core::StringBuilder>(
          ::modules::bapel_core::inherents::Ptr<int64_t>::mk(n),
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_core::StringBuilder>::mk(sb),
          "");
      ::modules::bapel_core::traits::
          Writer<::modules::bapel_core::StringBuilder>::write_str(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_core::StringBuilder>::mk(sb),
              " 0x");
      ::modules::bapel_core::traits::Formatter<int64_t>::template format<
          ::modules::bapel_core::StringBuilder>(
          ::modules::bapel_core::inherents::Ptr<int64_t>::mk(n),
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_core::StringBuilder>::mk(sb),
          "x");
      ::modules::bapel_core::traits::
          Writer<::modules::bapel_core::StringBuilder>::write_str(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_core::StringBuilder>::mk(sb),
              " 0X");
      ::modules::bapel_core::traits::Formatter<int64_t>::template format<
          ::modules::bapel_core::StringBuilder>(
          ::modules::bapel_core::inherents::Ptr<int64_t>::mk(n),
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_core::StringBuilder>::mk(sb),
          "X");
      ::modules::bapel_core::traits::
          Writer<::modules::bapel_core::StringBuilder>::write_str(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_core::StringBuilder>::mk(sb),
              " ");
      bool b = true;
      ::modules::bapel_core::traits::Formatter<bool>::template format<
          ::modules::bapel_core::StringBuilder>(
          ::modules::bapel_core::inherents::Ptr<bool>::mk(b),
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_core::StringBuilder>::mk(sb),
          "unknown_spec");
      ::modules::bapel_core::traits::
          Writer<::modules::bapel_core::StringBuilder>::write_str(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_core::StringBuilder>::mk(sb),
              " ");
      ::modules::formatting::Point p = {.x = static_cast<int64_t>(3),
                                        .y = static_cast<int64_t>(4)};
      ::modules::bapel_core::traits::Formatter<::modules::formatting::Point>::
          template format<::modules::bapel_core::StringBuilder>(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::formatting::Point>::mk(p),
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_core::StringBuilder>::mk(sb),
              "");
      ::modules::bapel_core::traits::
          Writer<::modules::bapel_core::StringBuilder>::write_str(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_core::StringBuilder>::mk(sb),
              " ");
      ::modules::bapel_core::traits::Formatter<::modules::formatting::Point>::
          template format<::modules::bapel_core::StringBuilder>(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::formatting::Point>::mk(p),
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_core::StringBuilder>::mk(sb),
              "pos");
      ::modules::bapel_core::Stdout out =
          ::modules::bapel_core::inherents::Stdout::mk();
      ::modules::bapel_core::traits::Formatter<::modules::formatting::Point>::
          template format<::modules::bapel_core::Stdout>(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::formatting::Point>::mk(p),
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_core::Stdout>::mk(out),
              "pos");
      ::modules::bapel_core::traits::Writer<::modules::bapel_core::Stdout>::
          write_char(::modules::bapel_core::inherents::Ptr<
                         ::modules::bapel_core::Stdout>::mk(out),
                     '\n');
      ::modules::bapel_core::String frozen =
          ::modules::bapel_core::inherents::StringBuilder::freeze(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_core::StringBuilder>::mk(sb));
      return ::modules::bapel_core::inherents::String::size(frozen);
    }
  };
}

}  // namespace modules::formatting
