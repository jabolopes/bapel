#pragma once

#include "bapel/compiler/comp.h"
#include "comp/module_finder.h"

#include <memory>

namespace comp {

class Querier {
 public:
  Querier()
      : session_arena_(std::make_shared<bapel::ArenaRegion>()),
        inner_(::inherents::CompQuerier::mk(&session_arena_->region, finder_.inner())) {}
  explicit Querier(ModuleFinder finder)
      : finder_(std::move(finder)),
        session_arena_(std::make_shared<bapel::ArenaRegion>()),
        inner_(::inherents::CompQuerier::mk(&session_arena_->region, finder_.inner())) {}

  bapel::Region* session_region() const { return &session_arena_->region; }
  ::CompQuerier* comp_querier() const { return &inner_; }

 private:
  ModuleFinder finder_;
  mutable std::shared_ptr<bapel::ArenaRegion> session_arena_;
  mutable ::CompQuerier inner_;
};

// @bpl: pub type comp::Session
struct Session {
  Querier querier;

  Session() : querier(ModuleFinder({}, {{"", "."}})) {}
  explicit Session(Querier q) : querier(std::move(q)) {}
};

// @bpl: pub comp::mk_session: () -> comp::Session
inline Session mk_session() {
  return Session();
}

}  // namespace comp
