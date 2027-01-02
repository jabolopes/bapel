
#include "formatting.h"

#include "bapel/core.h"
#include "bapel/format.h"
#include "bapel/region.h"

namespace modules::formatting {
int64_t test_formatting() {
  {
    bapel::ArenaRegion __arena_r("r", &bapel::global_region());
    bapel::Region* r = &__arena_r.region;
    {
      ::modules::bapel_format::StringBuilder sb =
          ::modules::bapel_format::inherents::StringBuilder::mk(r);
      ::modules::bapel_core::String s = "hello";
      ::modules::bapel_format::traits::
          Formatter<::modules::bapel_core::String>::template format<
              ::modules::bapel_format::StringBuilder>(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_core::String>::mk(s),
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_format::StringBuilder>::mk(sb),
              "");
      ::modules::bapel_format::traits::
          Writer<::modules::bapel_format::StringBuilder>::write_char(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_format::StringBuilder>::mk(sb),
              ' ');
      int64_t n = static_cast<int64_t>(255);
      ::modules::bapel_format::traits::Formatter<int64_t>::template format<
          ::modules::bapel_format::StringBuilder>(
          ::modules::bapel_core::inherents::Ptr<int64_t>::mk(n),
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_format::StringBuilder>::mk(sb),
          "");
      ::modules::bapel_format::traits::
          Writer<::modules::bapel_format::StringBuilder>::write_str(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_format::StringBuilder>::mk(sb),
              " 0x");
      ::modules::bapel_format::traits::Formatter<int64_t>::template format<
          ::modules::bapel_format::StringBuilder>(
          ::modules::bapel_core::inherents::Ptr<int64_t>::mk(n),
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_format::StringBuilder>::mk(sb),
          "x");
      ::modules::bapel_format::traits::
          Writer<::modules::bapel_format::StringBuilder>::write_str(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_format::StringBuilder>::mk(sb),
              " 0X");
      ::modules::bapel_format::traits::Formatter<int64_t>::template format<
          ::modules::bapel_format::StringBuilder>(
          ::modules::bapel_core::inherents::Ptr<int64_t>::mk(n),
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_format::StringBuilder>::mk(sb),
          "X");
      ::modules::bapel_format::traits::
          Writer<::modules::bapel_format::StringBuilder>::write_str(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_format::StringBuilder>::mk(sb),
              " ");
      bool b = true;
      ::modules::bapel_format::traits::Formatter<bool>::template format<
          ::modules::bapel_format::StringBuilder>(
          ::modules::bapel_core::inherents::Ptr<bool>::mk(b),
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_format::StringBuilder>::mk(sb),
          "unknown_spec");
      ::modules::bapel_format::traits::
          Writer<::modules::bapel_format::StringBuilder>::write_str(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_format::StringBuilder>::mk(sb),
              " ");
      ::modules::formatting::Point p = {.x = static_cast<int64_t>(3),
                                        .y = static_cast<int64_t>(4)};
      ::modules::bapel_format::traits::Formatter<::modules::formatting::Point>::
          template format<::modules::bapel_format::StringBuilder>(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::formatting::Point>::mk(p),
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_format::StringBuilder>::mk(sb),
              "");
      ::modules::bapel_format::traits::
          Writer<::modules::bapel_format::StringBuilder>::write_str(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_format::StringBuilder>::mk(sb),
              " ");
      ::modules::bapel_format::traits::Formatter<::modules::formatting::Point>::
          template format<::modules::bapel_format::StringBuilder>(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::formatting::Point>::mk(p),
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_format::StringBuilder>::mk(sb),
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
        ::modules::bapel_core::Ptr<::modules::bapel_format::StringBuilder>
            __bpl_w0 = ::modules::bapel_core::inherents::Ptr<
                ::modules::bapel_format::StringBuilder>::mk(sb);
        ::modules::bapel_format::traits::Writer<
            ::modules::bapel_format::StringBuilder>::write_str(__bpl_w0, " | ");
        {
          ::modules::bapel_core::String __bpl_v1 = s;
          ::modules::bapel_format::traits::
              Formatter<::modules::bapel_core::String>::template format<
                  ::modules::bapel_format::StringBuilder>(
                  ::modules::bapel_core::inherents::Ptr<
                      ::modules::bapel_core::String>::mk(__bpl_v1),
                  __bpl_w0, "");
          std::monostate();
        };
        ::modules::bapel_format::traits::Writer<
            ::modules::bapel_format::StringBuilder>::write_str(__bpl_w0, " ");
        {
          int64_t __bpl_v2 = n;
          ::modules::bapel_format::traits::Formatter<int64_t>::template format<
              ::modules::bapel_format::StringBuilder>(
              ::modules::bapel_core::inherents::Ptr<int64_t>::mk(__bpl_v2),
              __bpl_w0, "");
          std::monostate();
        };
        ::modules::bapel_format::traits::Writer<
            ::modules::bapel_format::StringBuilder>::write_str(__bpl_w0, " 0x");
        {
          int64_t __bpl_v3 = n;
          ::modules::bapel_format::traits::Formatter<int64_t>::template format<
              ::modules::bapel_format::StringBuilder>(
              ::modules::bapel_core::inherents::Ptr<int64_t>::mk(__bpl_v3),
              __bpl_w0, "x");
          std::monostate();
        };
        ::modules::bapel_format::traits::Writer<
            ::modules::bapel_format::StringBuilder>::write_str(__bpl_w0, " 0X");
        {
          int64_t __bpl_v4 = n;
          ::modules::bapel_format::traits::Formatter<int64_t>::template format<
              ::modules::bapel_format::StringBuilder>(
              ::modules::bapel_core::inherents::Ptr<int64_t>::mk(__bpl_v4),
              __bpl_w0, "X");
          std::monostate();
        };
        ::modules::bapel_format::traits::Writer<
            ::modules::bapel_format::StringBuilder>::write_str(__bpl_w0, " ");
        {
          bool __bpl_v5 = b;
          ::modules::bapel_format::traits::Formatter<bool>::template format<
              ::modules::bapel_format::StringBuilder>(
              ::modules::bapel_core::inherents::Ptr<bool>::mk(__bpl_v5),
              __bpl_w0, "unknown");
          std::monostate();
        };
        ::modules::bapel_format::traits::Writer<
            ::modules::bapel_format::StringBuilder>::write_str(__bpl_w0, " ");
        {
          ::modules::formatting::Point __bpl_v6 = p;
          ::modules::bapel_format::traits::
              Formatter<::modules::formatting::Point>::template format<
                  ::modules::bapel_format::StringBuilder>(
                  ::modules::bapel_core::inherents::Ptr<
                      ::modules::formatting::Point>::mk(__bpl_v6),
                  __bpl_w0, "");
          std::monostate();
        };
        ::modules::bapel_format::traits::Writer<
            ::modules::bapel_format::StringBuilder>::write_str(__bpl_w0, " ");
        {
          ::modules::formatting::Point __bpl_v7 = p;
          ::modules::bapel_format::traits::
              Formatter<::modules::formatting::Point>::template format<
                  ::modules::bapel_format::StringBuilder>(
                  ::modules::bapel_core::inherents::Ptr<
                      ::modules::formatting::Point>::mk(__bpl_v7),
                  __bpl_w0, "pos");
          std::monostate();
        };
        ::modules::bapel_format::traits::Writer<
            ::modules::bapel_format::StringBuilder>::write_str(__bpl_w0,
                                                               " {ok} sum=");
        {
          int64_t __bpl_v8 =
              ::modules::bapel_core::traits::Numeric<int64_t>::add(p.x, p.y);
          ::modules::bapel_format::traits::Formatter<int64_t>::template format<
              ::modules::bapel_format::StringBuilder>(
              ::modules::bapel_core::inherents::Ptr<int64_t>::mk(__bpl_v8),
              __bpl_w0, "");
          std::monostate();
        };
        std::monostate();
      };
      {
        ::modules::bapel_core::Ptr<::modules::bapel_format::Stdout> __bpl_w9 =
            ::modules::bapel_core::inherents::Ptr<
                ::modules::bapel_format::Stdout>::mk(out);
        ::modules::bapel_format::traits::Writer<
            ::modules::bapel_format::Stdout>::write_str(__bpl_w9, "Point=");
        {
          ::modules::formatting::Point __bpl_v10 = p;
          ::modules::bapel_format::traits::
              Formatter<::modules::formatting::Point>::template format<
                  ::modules::bapel_format::Stdout>(
                  ::modules::bapel_core::inherents::Ptr<
                      ::modules::formatting::Point>::mk(__bpl_v10),
                  __bpl_w9, "pos");
          std::monostate();
        };
        ::modules::bapel_format::traits::Writer<
            ::modules::bapel_format::Stdout>::write_str(__bpl_w9, "\n");
        std::monostate();
      };
      ::modules::bapel_core::String frozen =
          ::modules::bapel_format::inherents::StringBuilder::freeze(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_format::StringBuilder>::mk(sb));
      return ::modules::bapel_core::inherents::String::size(frozen);
    }
  };
}

}  // namespace modules::formatting
