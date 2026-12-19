
#include "bapel/core.h"
#include "bapel/format.h"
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
      ::modules::bapel_format::traits::
          Formatter<::modules::bapel_core::String>::template format<
              ::modules::bapel_core::StringBuilder>(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_core::String>::mk(s),
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_core::StringBuilder>::mk(sb),
              "");
      ::modules::bapel_format::traits::
          Writer<::modules::bapel_core::StringBuilder>::write_char(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_core::StringBuilder>::mk(sb),
              ' ');
      int64_t n = static_cast<int64_t>(255);
      ::modules::bapel_format::traits::Formatter<int64_t>::template format<
          ::modules::bapel_core::StringBuilder>(
          ::modules::bapel_core::inherents::Ptr<int64_t>::mk(n),
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_core::StringBuilder>::mk(sb),
          "");
      ::modules::bapel_format::traits::
          Writer<::modules::bapel_core::StringBuilder>::write_str(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_core::StringBuilder>::mk(sb),
              " 0x");
      ::modules::bapel_format::traits::Formatter<int64_t>::template format<
          ::modules::bapel_core::StringBuilder>(
          ::modules::bapel_core::inherents::Ptr<int64_t>::mk(n),
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_core::StringBuilder>::mk(sb),
          "x");
      ::modules::bapel_format::traits::
          Writer<::modules::bapel_core::StringBuilder>::write_str(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_core::StringBuilder>::mk(sb),
              " 0X");
      ::modules::bapel_format::traits::Formatter<int64_t>::template format<
          ::modules::bapel_core::StringBuilder>(
          ::modules::bapel_core::inherents::Ptr<int64_t>::mk(n),
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_core::StringBuilder>::mk(sb),
          "X");
      ::modules::bapel_format::traits::
          Writer<::modules::bapel_core::StringBuilder>::write_str(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_core::StringBuilder>::mk(sb),
              " ");
      bool b = true;
      ::modules::bapel_format::traits::Formatter<bool>::template format<
          ::modules::bapel_core::StringBuilder>(
          ::modules::bapel_core::inherents::Ptr<bool>::mk(b),
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_core::StringBuilder>::mk(sb),
          "unknown_spec");
      ::modules::bapel_format::traits::
          Writer<::modules::bapel_core::StringBuilder>::write_str(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_core::StringBuilder>::mk(sb),
              " ");
      ::modules::formatting::Point p = {.x = static_cast<int64_t>(3),
                                        .y = static_cast<int64_t>(4)};
      ::modules::bapel_format::traits::Formatter<::modules::formatting::Point>::
          template format<::modules::bapel_core::StringBuilder>(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::formatting::Point>::mk(p),
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_core::StringBuilder>::mk(sb),
              "");
      ::modules::bapel_format::traits::
          Writer<::modules::bapel_core::StringBuilder>::write_str(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_core::StringBuilder>::mk(sb),
              " ");
      ::modules::bapel_format::traits::Formatter<::modules::formatting::Point>::
          template format<::modules::bapel_core::StringBuilder>(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::formatting::Point>::mk(p),
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_core::StringBuilder>::mk(sb),
              "pos");
      ::modules::bapel_format::Stdout out =
          ::modules::bapel_format::inherents::Stdout::mk();
      ::modules::bapel_format::traits::Formatter<::modules::formatting::Point>::
          template format<::modules::bapel_format::Stdout>(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::formatting::Point>::mk(p),
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_format::Stdout>::mk(out),
              "pos");
      ::modules::bapel_format::traits::Writer<::modules::bapel_format::Stdout>::
          write_char(::modules::bapel_core::inherents::Ptr<
                         ::modules::bapel_format::Stdout>::mk(out),
                     '\n');
      {
        ::modules::bapel_core::Ptr<::modules::bapel_core::StringBuilder> __w =
            ::modules::bapel_core::inherents::Ptr<
                ::modules::bapel_core::StringBuilder>::mk(sb);
        ::modules::bapel_format::traits::Writer<
            ::modules::bapel_core::StringBuilder>::write_str(__w, " | ");
        {
          ::modules::bapel_core::String __v = s;
          ::modules::bapel_format::traits::
              Formatter<::modules::bapel_core::String>::template format<
                  ::modules::bapel_core::StringBuilder>(
                  ::modules::bapel_core::inherents::Ptr<
                      ::modules::bapel_core::String>::mk(__v),
                  __w, "");
          std::monostate();
        };
        ::modules::bapel_format::traits::Writer<
            ::modules::bapel_core::StringBuilder>::write_str(__w, " ");
        {
          int64_t __v = n;
          ::modules::bapel_format::traits::Formatter<int64_t>::template format<
              ::modules::bapel_core::StringBuilder>(
              ::modules::bapel_core::inherents::Ptr<int64_t>::mk(__v), __w, "");
          std::monostate();
        };
        ::modules::bapel_format::traits::Writer<
            ::modules::bapel_core::StringBuilder>::write_str(__w, " 0x");
        {
          int64_t __v = n;
          ::modules::bapel_format::traits::Formatter<int64_t>::template format<
              ::modules::bapel_core::StringBuilder>(
              ::modules::bapel_core::inherents::Ptr<int64_t>::mk(__v), __w,
              "x");
          std::monostate();
        };
        ::modules::bapel_format::traits::Writer<
            ::modules::bapel_core::StringBuilder>::write_str(__w, " 0X");
        {
          int64_t __v = n;
          ::modules::bapel_format::traits::Formatter<int64_t>::template format<
              ::modules::bapel_core::StringBuilder>(
              ::modules::bapel_core::inherents::Ptr<int64_t>::mk(__v), __w,
              "X");
          std::monostate();
        };
        ::modules::bapel_format::traits::Writer<
            ::modules::bapel_core::StringBuilder>::write_str(__w, " ");
        {
          bool __v = b;
          ::modules::bapel_format::traits::Formatter<bool>::template format<
              ::modules::bapel_core::StringBuilder>(
              ::modules::bapel_core::inherents::Ptr<bool>::mk(__v), __w,
              "unknown");
          std::monostate();
        };
        ::modules::bapel_format::traits::Writer<
            ::modules::bapel_core::StringBuilder>::write_str(__w, " ");
        {
          ::modules::formatting::Point __v = p;
          ::modules::bapel_format::traits::
              Formatter<::modules::formatting::Point>::template format<
                  ::modules::bapel_core::StringBuilder>(
                  ::modules::bapel_core::inherents::Ptr<
                      ::modules::formatting::Point>::mk(__v),
                  __w, "");
          std::monostate();
        };
        ::modules::bapel_format::traits::Writer<
            ::modules::bapel_core::StringBuilder>::write_str(__w, " ");
        {
          ::modules::formatting::Point __v = p;
          ::modules::bapel_format::traits::
              Formatter<::modules::formatting::Point>::template format<
                  ::modules::bapel_core::StringBuilder>(
                  ::modules::bapel_core::inherents::Ptr<
                      ::modules::formatting::Point>::mk(__v),
                  __w, "pos");
          std::monostate();
        };
        ::modules::bapel_format::traits::Writer<
            ::modules::bapel_core::StringBuilder>::write_str(__w, " {ok} sum=");
        {
          int64_t __v = (p.x) + (p.y);
          ::modules::bapel_format::traits::Formatter<int64_t>::template format<
              ::modules::bapel_core::StringBuilder>(
              ::modules::bapel_core::inherents::Ptr<int64_t>::mk(__v), __w, "");
          std::monostate();
        };
        std::monostate();
      };
      {
        ::modules::bapel_core::Ptr<::modules::bapel_format::Stdout> __w =
            ::modules::bapel_core::inherents::Ptr<
                ::modules::bapel_format::Stdout>::mk(out);
        ::modules::bapel_format::traits::Writer<
            ::modules::bapel_format::Stdout>::write_str(__w, "Point=");
        {
          ::modules::formatting::Point __v = p;
          ::modules::bapel_format::traits::
              Formatter<::modules::formatting::Point>::template format<
                  ::modules::bapel_format::Stdout>(
                  ::modules::bapel_core::inherents::Ptr<
                      ::modules::formatting::Point>::mk(__v),
                  __w, "pos");
          std::monostate();
        };
        ::modules::bapel_format::traits::Writer<
            ::modules::bapel_format::Stdout>::write_str(__w, "\n");
        std::monostate();
      };
      ::modules::bapel_core::String frozen =
          ::modules::bapel_core::inherents::StringBuilder::freeze(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_core::StringBuilder>::mk(sb));
      return ::modules::bapel_core::inherents::String::size(frozen);
    }
  };
}

}  // namespace modules::formatting
