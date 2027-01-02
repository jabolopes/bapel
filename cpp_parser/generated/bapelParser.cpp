
// Generated from bapel.g4 by ANTLR 4.9.2


#include "bapelVisitor.h"

#include "bapelParser.h"


using namespace antlrcpp;
using namespace antlr4;

bapelParser::bapelParser(TokenStream *input) : Parser(input) {
  _interpreter = new atn::ParserATNSimulator(this, _atn, _decisionToDFA, _sharedContextCache);
}

bapelParser::~bapelParser() {
  delete _interpreter;
}

std::string bapelParser::getGrammarFileName() const {
  return "bapel.g4";
}

const std::vector<std::string>& bapelParser::getRuleNames() const {
  return _ruleNames;
}

dfa::Vocabulary& bapelParser::getVocabulary() const {
  return _vocabulary;
}


//----------------- SourceFileContext ------------------------------------------------------------------

bapelParser::SourceFileContext::SourceFileContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}


size_t bapelParser::SourceFileContext::getRuleIndex() const {
  return bapelParser::RuleSourceFile;
}

void bapelParser::SourceFileContext::copyFrom(SourceFileContext *ctx) {
  ParserRuleContext::copyFrom(ctx);
}

//----------------- ImplSourceFileContext ------------------------------------------------------------------

bapelParser::ImplementsHeaderContext* bapelParser::ImplSourceFileContext::implementsHeader() {
  return getRuleContext<bapelParser::ImplementsHeaderContext>(0);
}

tree::TerminalNode* bapelParser::ImplSourceFileContext::EOF() {
  return getToken(bapelParser::EOF, 0);
}

bapelParser::ImportsSectionContext* bapelParser::ImplSourceFileContext::importsSection() {
  return getRuleContext<bapelParser::ImportsSectionContext>(0);
}

bapelParser::ImplsSectionContext* bapelParser::ImplSourceFileContext::implsSection() {
  return getRuleContext<bapelParser::ImplsSectionContext>(0);
}

bapelParser::FlagsSectionContext* bapelParser::ImplSourceFileContext::flagsSection() {
  return getRuleContext<bapelParser::FlagsSectionContext>(0);
}

bapelParser::SourcesContext* bapelParser::ImplSourceFileContext::sources() {
  return getRuleContext<bapelParser::SourcesContext>(0);
}

bapelParser::ImplSourceFileContext::ImplSourceFileContext(SourceFileContext *ctx) { copyFrom(ctx); }


antlrcpp::Any bapelParser::ImplSourceFileContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitImplSourceFile(this);
  else
    return visitor->visitChildren(this);
}
//----------------- BaseSourceFileContext ------------------------------------------------------------------

bapelParser::ModuleHeaderContext* bapelParser::BaseSourceFileContext::moduleHeader() {
  return getRuleContext<bapelParser::ModuleHeaderContext>(0);
}

tree::TerminalNode* bapelParser::BaseSourceFileContext::EOF() {
  return getToken(bapelParser::EOF, 0);
}

bapelParser::ImportsSectionContext* bapelParser::BaseSourceFileContext::importsSection() {
  return getRuleContext<bapelParser::ImportsSectionContext>(0);
}

bapelParser::ImplsSectionContext* bapelParser::BaseSourceFileContext::implsSection() {
  return getRuleContext<bapelParser::ImplsSectionContext>(0);
}

bapelParser::FlagsSectionContext* bapelParser::BaseSourceFileContext::flagsSection() {
  return getRuleContext<bapelParser::FlagsSectionContext>(0);
}

bapelParser::SourcesContext* bapelParser::BaseSourceFileContext::sources() {
  return getRuleContext<bapelParser::SourcesContext>(0);
}

bapelParser::BaseSourceFileContext::BaseSourceFileContext(SourceFileContext *ctx) { copyFrom(ctx); }


antlrcpp::Any bapelParser::BaseSourceFileContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitBaseSourceFile(this);
  else
    return visitor->visitChildren(this);
}
bapelParser::SourceFileContext* bapelParser::sourceFile() {
  SourceFileContext *_localctx = _tracker.createInstance<SourceFileContext>(_ctx, getState());
  enterRule(_localctx, 0, bapelParser::RuleSourceFile);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    setState(222);
    _errHandler->sync(this);
    switch (_input->LA(1)) {
      case bapelParser::MODULE:
      case bapelParser::PUB: {
        _localctx = dynamic_cast<SourceFileContext *>(_tracker.createInstance<bapelParser::BaseSourceFileContext>(_localctx));
        enterOuterAlt(_localctx, 1);
        setState(192);
        moduleHeader();
        setState(194);
        _errHandler->sync(this);

        _la = _input->LA(1);
        if (_la == bapelParser::IMPORTS) {
          setState(193);
          importsSection();
        }
        setState(197);
        _errHandler->sync(this);

        _la = _input->LA(1);
        if (_la == bapelParser::IMPLS) {
          setState(196);
          implsSection();
        }
        setState(200);
        _errHandler->sync(this);

        _la = _input->LA(1);
        if (_la == bapelParser::FLAGS) {
          setState(199);
          flagsSection();
        }
        setState(203);
        _errHandler->sync(this);

        _la = _input->LA(1);
        if ((((_la & ~ 0x3fULL) == 0) &&
          ((1ULL << _la) & ((1ULL << bapelParser::PUB)
          | (1ULL << bapelParser::DECL)
          | (1ULL << bapelParser::FN)
          | (1ULL << bapelParser::TYPE)
          | (1ULL << bapelParser::SCOPE)
          | (1ULL << bapelParser::TRAIT)
          | (1ULL << bapelParser::IMPL)
          | (1ULL << bapelParser::EXTERN))) != 0)) {
          setState(202);
          sources();
        }
        setState(205);
        match(bapelParser::EOF);
        break;
      }

      case bapelParser::IMPLEMENTS: {
        _localctx = dynamic_cast<SourceFileContext *>(_tracker.createInstance<bapelParser::ImplSourceFileContext>(_localctx));
        enterOuterAlt(_localctx, 2);
        setState(207);
        implementsHeader();
        setState(209);
        _errHandler->sync(this);

        _la = _input->LA(1);
        if (_la == bapelParser::IMPORTS) {
          setState(208);
          importsSection();
        }
        setState(212);
        _errHandler->sync(this);

        _la = _input->LA(1);
        if (_la == bapelParser::IMPLS) {
          setState(211);
          implsSection();
        }
        setState(215);
        _errHandler->sync(this);

        _la = _input->LA(1);
        if (_la == bapelParser::FLAGS) {
          setState(214);
          flagsSection();
        }
        setState(218);
        _errHandler->sync(this);

        _la = _input->LA(1);
        if ((((_la & ~ 0x3fULL) == 0) &&
          ((1ULL << _la) & ((1ULL << bapelParser::PUB)
          | (1ULL << bapelParser::DECL)
          | (1ULL << bapelParser::FN)
          | (1ULL << bapelParser::TYPE)
          | (1ULL << bapelParser::SCOPE)
          | (1ULL << bapelParser::TRAIT)
          | (1ULL << bapelParser::IMPL)
          | (1ULL << bapelParser::EXTERN))) != 0)) {
          setState(217);
          sources();
        }
        setState(220);
        match(bapelParser::EOF);
        break;
      }

    default:
      throw NoViableAltException(this);
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- ModuleHeaderContext ------------------------------------------------------------------

bapelParser::ModuleHeaderContext::ModuleHeaderContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::ModuleHeaderContext::MODULE() {
  return getToken(bapelParser::MODULE, 0);
}

bapelParser::ModuleIDContext* bapelParser::ModuleHeaderContext::moduleID() {
  return getRuleContext<bapelParser::ModuleIDContext>(0);
}

tree::TerminalNode* bapelParser::ModuleHeaderContext::PUB() {
  return getToken(bapelParser::PUB, 0);
}


size_t bapelParser::ModuleHeaderContext::getRuleIndex() const {
  return bapelParser::RuleModuleHeader;
}


antlrcpp::Any bapelParser::ModuleHeaderContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitModuleHeader(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::ModuleHeaderContext* bapelParser::moduleHeader() {
  ModuleHeaderContext *_localctx = _tracker.createInstance<ModuleHeaderContext>(_ctx, getState());
  enterRule(_localctx, 2, bapelParser::RuleModuleHeader);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(225);
    _errHandler->sync(this);

    _la = _input->LA(1);
    if (_la == bapelParser::PUB) {
      setState(224);
      match(bapelParser::PUB);
    }
    setState(227);
    match(bapelParser::MODULE);
    setState(228);
    moduleID();
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- ImplementsHeaderContext ------------------------------------------------------------------

bapelParser::ImplementsHeaderContext::ImplementsHeaderContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::ImplementsHeaderContext::IMPLEMENTS() {
  return getToken(bapelParser::IMPLEMENTS, 0);
}

bapelParser::ModuleIDContext* bapelParser::ImplementsHeaderContext::moduleID() {
  return getRuleContext<bapelParser::ModuleIDContext>(0);
}


size_t bapelParser::ImplementsHeaderContext::getRuleIndex() const {
  return bapelParser::RuleImplementsHeader;
}


antlrcpp::Any bapelParser::ImplementsHeaderContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitImplementsHeader(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::ImplementsHeaderContext* bapelParser::implementsHeader() {
  ImplementsHeaderContext *_localctx = _tracker.createInstance<ImplementsHeaderContext>(_ctx, getState());
  enterRule(_localctx, 4, bapelParser::RuleImplementsHeader);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(230);
    match(bapelParser::IMPLEMENTS);
    setState(231);
    moduleID();
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- WorkspaceContext ------------------------------------------------------------------

bapelParser::WorkspaceContext::WorkspaceContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::WorkspaceContext::WORKSPACE() {
  return getToken(bapelParser::WORKSPACE, 0);
}

tree::TerminalNode* bapelParser::WorkspaceContext::LBRACE() {
  return getToken(bapelParser::LBRACE, 0);
}

bapelParser::PackagesSectionContext* bapelParser::WorkspaceContext::packagesSection() {
  return getRuleContext<bapelParser::PackagesSectionContext>(0);
}

tree::TerminalNode* bapelParser::WorkspaceContext::RBRACE() {
  return getToken(bapelParser::RBRACE, 0);
}


size_t bapelParser::WorkspaceContext::getRuleIndex() const {
  return bapelParser::RuleWorkspace;
}


antlrcpp::Any bapelParser::WorkspaceContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitWorkspace(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::WorkspaceContext* bapelParser::workspace() {
  WorkspaceContext *_localctx = _tracker.createInstance<WorkspaceContext>(_ctx, getState());
  enterRule(_localctx, 6, bapelParser::RuleWorkspace);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(233);
    match(bapelParser::WORKSPACE);
    setState(234);
    match(bapelParser::LBRACE);
    setState(235);
    packagesSection();
    setState(236);
    match(bapelParser::RBRACE);
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- PackagesSectionContext ------------------------------------------------------------------

bapelParser::PackagesSectionContext::PackagesSectionContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::PackagesSectionContext::PACKAGES() {
  return getToken(bapelParser::PACKAGES, 0);
}

tree::TerminalNode* bapelParser::PackagesSectionContext::LBRACE() {
  return getToken(bapelParser::LBRACE, 0);
}

tree::TerminalNode* bapelParser::PackagesSectionContext::RBRACE() {
  return getToken(bapelParser::RBRACE, 0);
}

std::vector<bapelParser::PackageRuleContext *> bapelParser::PackagesSectionContext::packageRule() {
  return getRuleContexts<bapelParser::PackageRuleContext>();
}

bapelParser::PackageRuleContext* bapelParser::PackagesSectionContext::packageRule(size_t i) {
  return getRuleContext<bapelParser::PackageRuleContext>(i);
}


size_t bapelParser::PackagesSectionContext::getRuleIndex() const {
  return bapelParser::RulePackagesSection;
}


antlrcpp::Any bapelParser::PackagesSectionContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitPackagesSection(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::PackagesSectionContext* bapelParser::packagesSection() {
  PackagesSectionContext *_localctx = _tracker.createInstance<PackagesSectionContext>(_ctx, getState());
  enterRule(_localctx, 8, bapelParser::RulePackagesSection);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(238);
    match(bapelParser::PACKAGES);
    setState(239);
    match(bapelParser::LBRACE);
    setState(241); 
    _errHandler->sync(this);
    _la = _input->LA(1);
    do {
      setState(240);
      packageRule();
      setState(243); 
      _errHandler->sync(this);
      _la = _input->LA(1);
    } while (_la == bapelParser::PREFIX

    || _la == bapelParser::MODULE);
    setState(245);
    match(bapelParser::RBRACE);
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- PackageRuleContext ------------------------------------------------------------------

bapelParser::PackageRuleContext::PackageRuleContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::PackageRuleContext::PREFIX() {
  return getToken(bapelParser::PREFIX, 0);
}

bapelParser::ModuleIDContext* bapelParser::PackageRuleContext::moduleID() {
  return getRuleContext<bapelParser::ModuleIDContext>(0);
}

tree::TerminalNode* bapelParser::PackageRuleContext::IN() {
  return getToken(bapelParser::IN, 0);
}

bapelParser::FilenameContext* bapelParser::PackageRuleContext::filename() {
  return getRuleContext<bapelParser::FilenameContext>(0);
}

tree::TerminalNode* bapelParser::PackageRuleContext::MODULE() {
  return getToken(bapelParser::MODULE, 0);
}


size_t bapelParser::PackageRuleContext::getRuleIndex() const {
  return bapelParser::RulePackageRule;
}


antlrcpp::Any bapelParser::PackageRuleContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitPackageRule(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::PackageRuleContext* bapelParser::packageRule() {
  PackageRuleContext *_localctx = _tracker.createInstance<PackageRuleContext>(_ctx, getState());
  enterRule(_localctx, 10, bapelParser::RulePackageRule);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    setState(257);
    _errHandler->sync(this);
    switch (_input->LA(1)) {
      case bapelParser::PREFIX: {
        enterOuterAlt(_localctx, 1);
        setState(247);
        match(bapelParser::PREFIX);
        setState(248);
        moduleID();
        setState(249);
        match(bapelParser::IN);
        setState(250);
        filename();
        break;
      }

      case bapelParser::MODULE: {
        enterOuterAlt(_localctx, 2);
        setState(252);
        match(bapelParser::MODULE);
        setState(253);
        moduleID();
        setState(254);
        match(bapelParser::IN);
        setState(255);
        filename();
        break;
      }

    default:
      throw NoViableAltException(this);
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- ImportsSectionContext ------------------------------------------------------------------

bapelParser::ImportsSectionContext::ImportsSectionContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::ImportsSectionContext::IMPORTS() {
  return getToken(bapelParser::IMPORTS, 0);
}

tree::TerminalNode* bapelParser::ImportsSectionContext::LBRACE() {
  return getToken(bapelParser::LBRACE, 0);
}

tree::TerminalNode* bapelParser::ImportsSectionContext::RBRACE() {
  return getToken(bapelParser::RBRACE, 0);
}

std::vector<bapelParser::ModuleIDContext *> bapelParser::ImportsSectionContext::moduleID() {
  return getRuleContexts<bapelParser::ModuleIDContext>();
}

bapelParser::ModuleIDContext* bapelParser::ImportsSectionContext::moduleID(size_t i) {
  return getRuleContext<bapelParser::ModuleIDContext>(i);
}


size_t bapelParser::ImportsSectionContext::getRuleIndex() const {
  return bapelParser::RuleImportsSection;
}


antlrcpp::Any bapelParser::ImportsSectionContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitImportsSection(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::ImportsSectionContext* bapelParser::importsSection() {
  ImportsSectionContext *_localctx = _tracker.createInstance<ImportsSectionContext>(_ctx, getState());
  enterRule(_localctx, 12, bapelParser::RuleImportsSection);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(259);
    match(bapelParser::IMPORTS);
    setState(260);
    match(bapelParser::LBRACE);
    setState(262); 
    _errHandler->sync(this);
    _la = _input->LA(1);
    do {
      setState(261);
      moduleID();
      setState(264); 
      _errHandler->sync(this);
      _la = _input->LA(1);
    } while (((((_la - 19) & ~ 0x3fULL) == 0) &&
      ((1ULL << (_la - 19)) & ((1ULL << (bapelParser::REGION - 19))
      | (1ULL << (bapelParser::SYNC - 19))
      | (1ULL << (bapelParser::IDENTIFIER - 19)))) != 0));
    setState(266);
    match(bapelParser::RBRACE);
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- ImplsSectionContext ------------------------------------------------------------------

bapelParser::ImplsSectionContext::ImplsSectionContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::ImplsSectionContext::IMPLS() {
  return getToken(bapelParser::IMPLS, 0);
}

tree::TerminalNode* bapelParser::ImplsSectionContext::LBRACE() {
  return getToken(bapelParser::LBRACE, 0);
}

tree::TerminalNode* bapelParser::ImplsSectionContext::RBRACE() {
  return getToken(bapelParser::RBRACE, 0);
}

std::vector<bapelParser::FilenameContext *> bapelParser::ImplsSectionContext::filename() {
  return getRuleContexts<bapelParser::FilenameContext>();
}

bapelParser::FilenameContext* bapelParser::ImplsSectionContext::filename(size_t i) {
  return getRuleContext<bapelParser::FilenameContext>(i);
}


size_t bapelParser::ImplsSectionContext::getRuleIndex() const {
  return bapelParser::RuleImplsSection;
}


antlrcpp::Any bapelParser::ImplsSectionContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitImplsSection(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::ImplsSectionContext* bapelParser::implsSection() {
  ImplsSectionContext *_localctx = _tracker.createInstance<ImplsSectionContext>(_ctx, getState());
  enterRule(_localctx, 14, bapelParser::RuleImplsSection);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(268);
    match(bapelParser::IMPLS);
    setState(269);
    match(bapelParser::LBRACE);
    setState(271); 
    _errHandler->sync(this);
    _la = _input->LA(1);
    do {
      setState(270);
      filename();
      setState(273); 
      _errHandler->sync(this);
      _la = _input->LA(1);
    } while (_la == bapelParser::STRING_LITERAL);
    setState(275);
    match(bapelParser::RBRACE);
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- FlagsSectionContext ------------------------------------------------------------------

bapelParser::FlagsSectionContext::FlagsSectionContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::FlagsSectionContext::FLAGS() {
  return getToken(bapelParser::FLAGS, 0);
}

tree::TerminalNode* bapelParser::FlagsSectionContext::LBRACE() {
  return getToken(bapelParser::LBRACE, 0);
}

tree::TerminalNode* bapelParser::FlagsSectionContext::RBRACE() {
  return getToken(bapelParser::RBRACE, 0);
}

std::vector<bapelParser::FilenameContext *> bapelParser::FlagsSectionContext::filename() {
  return getRuleContexts<bapelParser::FilenameContext>();
}

bapelParser::FilenameContext* bapelParser::FlagsSectionContext::filename(size_t i) {
  return getRuleContext<bapelParser::FilenameContext>(i);
}


size_t bapelParser::FlagsSectionContext::getRuleIndex() const {
  return bapelParser::RuleFlagsSection;
}


antlrcpp::Any bapelParser::FlagsSectionContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitFlagsSection(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::FlagsSectionContext* bapelParser::flagsSection() {
  FlagsSectionContext *_localctx = _tracker.createInstance<FlagsSectionContext>(_ctx, getState());
  enterRule(_localctx, 16, bapelParser::RuleFlagsSection);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(277);
    match(bapelParser::FLAGS);
    setState(278);
    match(bapelParser::LBRACE);
    setState(280); 
    _errHandler->sync(this);
    _la = _input->LA(1);
    do {
      setState(279);
      filename();
      setState(282); 
      _errHandler->sync(this);
      _la = _input->LA(1);
    } while (_la == bapelParser::STRING_LITERAL);
    setState(284);
    match(bapelParser::RBRACE);
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- ModuleIDContext ------------------------------------------------------------------

bapelParser::ModuleIDContext::ModuleIDContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

std::vector<tree::TerminalNode *> bapelParser::ModuleIDContext::IDENTIFIER() {
  return getTokens(bapelParser::IDENTIFIER);
}

tree::TerminalNode* bapelParser::ModuleIDContext::IDENTIFIER(size_t i) {
  return getToken(bapelParser::IDENTIFIER, i);
}

std::vector<tree::TerminalNode *> bapelParser::ModuleIDContext::REGION() {
  return getTokens(bapelParser::REGION);
}

tree::TerminalNode* bapelParser::ModuleIDContext::REGION(size_t i) {
  return getToken(bapelParser::REGION, i);
}

std::vector<tree::TerminalNode *> bapelParser::ModuleIDContext::SYNC() {
  return getTokens(bapelParser::SYNC);
}

tree::TerminalNode* bapelParser::ModuleIDContext::SYNC(size_t i) {
  return getToken(bapelParser::SYNC, i);
}

std::vector<tree::TerminalNode *> bapelParser::ModuleIDContext::DOT() {
  return getTokens(bapelParser::DOT);
}

tree::TerminalNode* bapelParser::ModuleIDContext::DOT(size_t i) {
  return getToken(bapelParser::DOT, i);
}


size_t bapelParser::ModuleIDContext::getRuleIndex() const {
  return bapelParser::RuleModuleID;
}


antlrcpp::Any bapelParser::ModuleIDContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitModuleID(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::ModuleIDContext* bapelParser::moduleID() {
  ModuleIDContext *_localctx = _tracker.createInstance<ModuleIDContext>(_ctx, getState());
  enterRule(_localctx, 18, bapelParser::RuleModuleID);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(286);
    _la = _input->LA(1);
    if (!(((((_la - 19) & ~ 0x3fULL) == 0) &&
      ((1ULL << (_la - 19)) & ((1ULL << (bapelParser::REGION - 19))
      | (1ULL << (bapelParser::SYNC - 19))
      | (1ULL << (bapelParser::IDENTIFIER - 19)))) != 0))) {
    _errHandler->recoverInline(this);
    }
    else {
      _errHandler->reportMatch(this);
      consume();
    }
    setState(291);
    _errHandler->sync(this);
    _la = _input->LA(1);
    while (_la == bapelParser::DOT) {
      setState(287);
      match(bapelParser::DOT);
      setState(288);
      _la = _input->LA(1);
      if (!(((((_la - 19) & ~ 0x3fULL) == 0) &&
        ((1ULL << (_la - 19)) & ((1ULL << (bapelParser::REGION - 19))
        | (1ULL << (bapelParser::SYNC - 19))
        | (1ULL << (bapelParser::IDENTIFIER - 19)))) != 0))) {
      _errHandler->recoverInline(this);
      }
      else {
        _errHandler->reportMatch(this);
        consume();
      }
      setState(293);
      _errHandler->sync(this);
      _la = _input->LA(1);
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- FilenameContext ------------------------------------------------------------------

bapelParser::FilenameContext::FilenameContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::FilenameContext::STRING_LITERAL() {
  return getToken(bapelParser::STRING_LITERAL, 0);
}


size_t bapelParser::FilenameContext::getRuleIndex() const {
  return bapelParser::RuleFilename;
}


antlrcpp::Any bapelParser::FilenameContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitFilename(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::FilenameContext* bapelParser::filename() {
  FilenameContext *_localctx = _tracker.createInstance<FilenameContext>(_ctx, getState());
  enterRule(_localctx, 20, bapelParser::RuleFilename);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(294);
    match(bapelParser::STRING_LITERAL);
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- SourcesContext ------------------------------------------------------------------

bapelParser::SourcesContext::SourcesContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

std::vector<bapelParser::SourceContext *> bapelParser::SourcesContext::source() {
  return getRuleContexts<bapelParser::SourceContext>();
}

bapelParser::SourceContext* bapelParser::SourcesContext::source(size_t i) {
  return getRuleContext<bapelParser::SourceContext>(i);
}


size_t bapelParser::SourcesContext::getRuleIndex() const {
  return bapelParser::RuleSources;
}


antlrcpp::Any bapelParser::SourcesContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitSources(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::SourcesContext* bapelParser::sources() {
  SourcesContext *_localctx = _tracker.createInstance<SourcesContext>(_ctx, getState());
  enterRule(_localctx, 22, bapelParser::RuleSources);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(297); 
    _errHandler->sync(this);
    _la = _input->LA(1);
    do {
      setState(296);
      source();
      setState(299); 
      _errHandler->sync(this);
      _la = _input->LA(1);
    } while ((((_la & ~ 0x3fULL) == 0) &&
      ((1ULL << _la) & ((1ULL << bapelParser::PUB)
      | (1ULL << bapelParser::DECL)
      | (1ULL << bapelParser::FN)
      | (1ULL << bapelParser::TYPE)
      | (1ULL << bapelParser::SCOPE)
      | (1ULL << bapelParser::TRAIT)
      | (1ULL << bapelParser::IMPL)
      | (1ULL << bapelParser::EXTERN))) != 0));
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- SourceContext ------------------------------------------------------------------

bapelParser::SourceContext::SourceContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

bapelParser::DeclNoExportContext* bapelParser::SourceContext::declNoExport() {
  return getRuleContext<bapelParser::DeclNoExportContext>(0);
}

bapelParser::FunctionNoExportContext* bapelParser::SourceContext::functionNoExport() {
  return getRuleContext<bapelParser::FunctionNoExportContext>(0);
}

tree::TerminalNode* bapelParser::SourceContext::PUB() {
  return getToken(bapelParser::PUB, 0);
}

bapelParser::TraitDeclContext* bapelParser::SourceContext::traitDecl() {
  return getRuleContext<bapelParser::TraitDeclContext>(0);
}

bapelParser::ImplBlockContext* bapelParser::SourceContext::implBlock() {
  return getRuleContext<bapelParser::ImplBlockContext>(0);
}

bapelParser::ScopeBlockContext* bapelParser::SourceContext::scopeBlock() {
  return getRuleContext<bapelParser::ScopeBlockContext>(0);
}

bapelParser::ExternBlockContext* bapelParser::SourceContext::externBlock() {
  return getRuleContext<bapelParser::ExternBlockContext>(0);
}


size_t bapelParser::SourceContext::getRuleIndex() const {
  return bapelParser::RuleSource;
}


antlrcpp::Any bapelParser::SourceContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitSource(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::SourceContext* bapelParser::source() {
  SourceContext *_localctx = _tracker.createInstance<SourceContext>(_ctx, getState());
  enterRule(_localctx, 24, bapelParser::RuleSource);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    setState(311);
    _errHandler->sync(this);
    switch (getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 17, _ctx)) {
    case 1: {
      enterOuterAlt(_localctx, 1);
      setState(301);
      declNoExport();
      break;
    }

    case 2: {
      enterOuterAlt(_localctx, 2);
      setState(302);
      functionNoExport();
      break;
    }

    case 3: {
      enterOuterAlt(_localctx, 3);
      setState(303);
      match(bapelParser::PUB);
      setState(304);
      functionNoExport();
      break;
    }

    case 4: {
      enterOuterAlt(_localctx, 4);
      setState(305);
      traitDecl();
      break;
    }

    case 5: {
      enterOuterAlt(_localctx, 5);
      setState(306);
      match(bapelParser::PUB);
      setState(307);
      traitDecl();
      break;
    }

    case 6: {
      enterOuterAlt(_localctx, 6);
      setState(308);
      implBlock();
      break;
    }

    case 7: {
      enterOuterAlt(_localctx, 7);
      setState(309);
      scopeBlock();
      break;
    }

    case 8: {
      enterOuterAlt(_localctx, 8);
      setState(310);
      externBlock();
      break;
    }

    default:
      break;
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- ExternBlockContext ------------------------------------------------------------------

bapelParser::ExternBlockContext::ExternBlockContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::ExternBlockContext::EXTERN() {
  return getToken(bapelParser::EXTERN, 0);
}

tree::TerminalNode* bapelParser::ExternBlockContext::LBRACE() {
  return getToken(bapelParser::LBRACE, 0);
}

tree::TerminalNode* bapelParser::ExternBlockContext::RBRACE() {
  return getToken(bapelParser::RBRACE, 0);
}

std::vector<bapelParser::ExternItemContext *> bapelParser::ExternBlockContext::externItem() {
  return getRuleContexts<bapelParser::ExternItemContext>();
}

bapelParser::ExternItemContext* bapelParser::ExternBlockContext::externItem(size_t i) {
  return getRuleContext<bapelParser::ExternItemContext>(i);
}


size_t bapelParser::ExternBlockContext::getRuleIndex() const {
  return bapelParser::RuleExternBlock;
}


antlrcpp::Any bapelParser::ExternBlockContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitExternBlock(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::ExternBlockContext* bapelParser::externBlock() {
  ExternBlockContext *_localctx = _tracker.createInstance<ExternBlockContext>(_ctx, getState());
  enterRule(_localctx, 26, bapelParser::RuleExternBlock);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(313);
    match(bapelParser::EXTERN);
    setState(314);
    match(bapelParser::LBRACE);
    setState(318);
    _errHandler->sync(this);
    _la = _input->LA(1);
    while ((((_la & ~ 0x3fULL) == 0) &&
      ((1ULL << _la) & ((1ULL << bapelParser::PUB)
      | (1ULL << bapelParser::DECL)
      | (1ULL << bapelParser::FN)
      | (1ULL << bapelParser::TYPE)
      | (1ULL << bapelParser::TRAIT)
      | (1ULL << bapelParser::IMPL))) != 0)) {
      setState(315);
      externItem();
      setState(320);
      _errHandler->sync(this);
      _la = _input->LA(1);
    }
    setState(321);
    match(bapelParser::RBRACE);
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- ExternItemContext ------------------------------------------------------------------

bapelParser::ExternItemContext::ExternItemContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

bapelParser::DeclNoExportContext* bapelParser::ExternItemContext::declNoExport() {
  return getRuleContext<bapelParser::DeclNoExportContext>(0);
}

tree::TerminalNode* bapelParser::ExternItemContext::FN() {
  return getToken(bapelParser::FN, 0);
}

bapelParser::IdContext* bapelParser::ExternItemContext::id() {
  return getRuleContext<bapelParser::IdContext>(0);
}

bapelParser::FunctionArgsContext* bapelParser::ExternItemContext::functionArgs() {
  return getRuleContext<bapelParser::FunctionArgsContext>(0);
}

tree::TerminalNode* bapelParser::ExternItemContext::ARROW() {
  return getToken(bapelParser::ARROW, 0);
}

bapelParser::Type_Context* bapelParser::ExternItemContext::type_() {
  return getRuleContext<bapelParser::Type_Context>(0);
}

tree::TerminalNode* bapelParser::ExternItemContext::PUB() {
  return getToken(bapelParser::PUB, 0);
}

bapelParser::TypeAbstractionContext* bapelParser::ExternItemContext::typeAbstraction() {
  return getRuleContext<bapelParser::TypeAbstractionContext>(0);
}

bapelParser::TraitDeclContext* bapelParser::ExternItemContext::traitDecl() {
  return getRuleContext<bapelParser::TraitDeclContext>(0);
}

bapelParser::ExternImplBlockContext* bapelParser::ExternItemContext::externImplBlock() {
  return getRuleContext<bapelParser::ExternImplBlockContext>(0);
}


size_t bapelParser::ExternItemContext::getRuleIndex() const {
  return bapelParser::RuleExternItem;
}


antlrcpp::Any bapelParser::ExternItemContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitExternItem(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::ExternItemContext* bapelParser::externItem() {
  ExternItemContext *_localctx = _tracker.createInstance<ExternItemContext>(_ctx, getState());
  enterRule(_localctx, 28, bapelParser::RuleExternItem);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    setState(340);
    _errHandler->sync(this);
    switch (getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 21, _ctx)) {
    case 1: {
      enterOuterAlt(_localctx, 1);
      setState(323);
      declNoExport();
      break;
    }

    case 2: {
      enterOuterAlt(_localctx, 2);
      setState(325);
      _errHandler->sync(this);

      _la = _input->LA(1);
      if (_la == bapelParser::PUB) {
        setState(324);
        match(bapelParser::PUB);
      }
      setState(327);
      match(bapelParser::FN);
      setState(328);
      id();
      setState(330);
      _errHandler->sync(this);

      _la = _input->LA(1);
      if (_la == bapelParser::LBRACKET) {
        setState(329);
        typeAbstraction();
      }
      setState(332);
      functionArgs();
      setState(333);
      match(bapelParser::ARROW);
      setState(334);
      type_();
      break;
    }

    case 3: {
      enterOuterAlt(_localctx, 3);
      setState(336);
      traitDecl();
      break;
    }

    case 4: {
      enterOuterAlt(_localctx, 4);
      setState(337);
      match(bapelParser::PUB);
      setState(338);
      traitDecl();
      break;
    }

    case 5: {
      enterOuterAlt(_localctx, 5);
      setState(339);
      externImplBlock();
      break;
    }

    default:
      break;
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- ExternImplBlockContext ------------------------------------------------------------------

bapelParser::ExternImplBlockContext::ExternImplBlockContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}


size_t bapelParser::ExternImplBlockContext::getRuleIndex() const {
  return bapelParser::RuleExternImplBlock;
}

void bapelParser::ExternImplBlockContext::copyFrom(ExternImplBlockContext *ctx) {
  ParserRuleContext::copyFrom(ctx);
}

//----------------- ExternTraitImplContext ------------------------------------------------------------------

tree::TerminalNode* bapelParser::ExternTraitImplContext::IMPL() {
  return getToken(bapelParser::IMPL, 0);
}

std::vector<bapelParser::Type_Context *> bapelParser::ExternTraitImplContext::type_() {
  return getRuleContexts<bapelParser::Type_Context>();
}

bapelParser::Type_Context* bapelParser::ExternTraitImplContext::type_(size_t i) {
  return getRuleContext<bapelParser::Type_Context>(i);
}

tree::TerminalNode* bapelParser::ExternTraitImplContext::FOR() {
  return getToken(bapelParser::FOR, 0);
}

tree::TerminalNode* bapelParser::ExternTraitImplContext::LBRACE() {
  return getToken(bapelParser::LBRACE, 0);
}

tree::TerminalNode* bapelParser::ExternTraitImplContext::RBRACE() {
  return getToken(bapelParser::RBRACE, 0);
}

bapelParser::TypeAbstractionContext* bapelParser::ExternTraitImplContext::typeAbstraction() {
  return getRuleContext<bapelParser::TypeAbstractionContext>(0);
}

std::vector<bapelParser::ExternMethodContext *> bapelParser::ExternTraitImplContext::externMethod() {
  return getRuleContexts<bapelParser::ExternMethodContext>();
}

bapelParser::ExternMethodContext* bapelParser::ExternTraitImplContext::externMethod(size_t i) {
  return getRuleContext<bapelParser::ExternMethodContext>(i);
}

bapelParser::ExternTraitImplContext::ExternTraitImplContext(ExternImplBlockContext *ctx) { copyFrom(ctx); }


antlrcpp::Any bapelParser::ExternTraitImplContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitExternTraitImpl(this);
  else
    return visitor->visitChildren(this);
}
//----------------- ExternInherentImplContext ------------------------------------------------------------------

tree::TerminalNode* bapelParser::ExternInherentImplContext::IMPL() {
  return getToken(bapelParser::IMPL, 0);
}

bapelParser::Type_Context* bapelParser::ExternInherentImplContext::type_() {
  return getRuleContext<bapelParser::Type_Context>(0);
}

tree::TerminalNode* bapelParser::ExternInherentImplContext::LBRACE() {
  return getToken(bapelParser::LBRACE, 0);
}

tree::TerminalNode* bapelParser::ExternInherentImplContext::RBRACE() {
  return getToken(bapelParser::RBRACE, 0);
}

bapelParser::TypeAbstractionContext* bapelParser::ExternInherentImplContext::typeAbstraction() {
  return getRuleContext<bapelParser::TypeAbstractionContext>(0);
}

std::vector<bapelParser::ExternMethodContext *> bapelParser::ExternInherentImplContext::externMethod() {
  return getRuleContexts<bapelParser::ExternMethodContext>();
}

bapelParser::ExternMethodContext* bapelParser::ExternInherentImplContext::externMethod(size_t i) {
  return getRuleContext<bapelParser::ExternMethodContext>(i);
}

bapelParser::ExternInherentImplContext::ExternInherentImplContext(ExternImplBlockContext *ctx) { copyFrom(ctx); }


antlrcpp::Any bapelParser::ExternInherentImplContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitExternInherentImpl(this);
  else
    return visitor->visitChildren(this);
}
bapelParser::ExternImplBlockContext* bapelParser::externImplBlock() {
  ExternImplBlockContext *_localctx = _tracker.createInstance<ExternImplBlockContext>(_ctx, getState());
  enterRule(_localctx, 30, bapelParser::RuleExternImplBlock);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    setState(372);
    _errHandler->sync(this);
    switch (getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 26, _ctx)) {
    case 1: {
      _localctx = dynamic_cast<ExternImplBlockContext *>(_tracker.createInstance<bapelParser::ExternTraitImplContext>(_localctx));
      enterOuterAlt(_localctx, 1);
      setState(342);
      match(bapelParser::IMPL);
      setState(344);
      _errHandler->sync(this);

      switch (getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 22, _ctx)) {
      case 1: {
        setState(343);
        typeAbstraction();
        break;
      }

      default:
        break;
      }
      setState(346);
      type_();
      setState(347);
      match(bapelParser::FOR);
      setState(348);
      type_();
      setState(349);
      match(bapelParser::LBRACE);
      setState(353);
      _errHandler->sync(this);
      _la = _input->LA(1);
      while (_la == bapelParser::FN) {
        setState(350);
        externMethod();
        setState(355);
        _errHandler->sync(this);
        _la = _input->LA(1);
      }
      setState(356);
      match(bapelParser::RBRACE);
      break;
    }

    case 2: {
      _localctx = dynamic_cast<ExternImplBlockContext *>(_tracker.createInstance<bapelParser::ExternInherentImplContext>(_localctx));
      enterOuterAlt(_localctx, 2);
      setState(358);
      match(bapelParser::IMPL);
      setState(360);
      _errHandler->sync(this);

      switch (getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 24, _ctx)) {
      case 1: {
        setState(359);
        typeAbstraction();
        break;
      }

      default:
        break;
      }
      setState(362);
      type_();
      setState(363);
      match(bapelParser::LBRACE);
      setState(367);
      _errHandler->sync(this);
      _la = _input->LA(1);
      while (_la == bapelParser::FN) {
        setState(364);
        externMethod();
        setState(369);
        _errHandler->sync(this);
        _la = _input->LA(1);
      }
      setState(370);
      match(bapelParser::RBRACE);
      break;
    }

    default:
      break;
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- ExternMethodContext ------------------------------------------------------------------

bapelParser::ExternMethodContext::ExternMethodContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::ExternMethodContext::FN() {
  return getToken(bapelParser::FN, 0);
}

bapelParser::IdContext* bapelParser::ExternMethodContext::id() {
  return getRuleContext<bapelParser::IdContext>(0);
}

bapelParser::FunctionArgsContext* bapelParser::ExternMethodContext::functionArgs() {
  return getRuleContext<bapelParser::FunctionArgsContext>(0);
}

tree::TerminalNode* bapelParser::ExternMethodContext::ARROW() {
  return getToken(bapelParser::ARROW, 0);
}

bapelParser::Type_Context* bapelParser::ExternMethodContext::type_() {
  return getRuleContext<bapelParser::Type_Context>(0);
}

bapelParser::TypeAbstractionContext* bapelParser::ExternMethodContext::typeAbstraction() {
  return getRuleContext<bapelParser::TypeAbstractionContext>(0);
}


size_t bapelParser::ExternMethodContext::getRuleIndex() const {
  return bapelParser::RuleExternMethod;
}


antlrcpp::Any bapelParser::ExternMethodContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitExternMethod(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::ExternMethodContext* bapelParser::externMethod() {
  ExternMethodContext *_localctx = _tracker.createInstance<ExternMethodContext>(_ctx, getState());
  enterRule(_localctx, 32, bapelParser::RuleExternMethod);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(374);
    match(bapelParser::FN);
    setState(375);
    id();
    setState(377);
    _errHandler->sync(this);

    _la = _input->LA(1);
    if (_la == bapelParser::LBRACKET) {
      setState(376);
      typeAbstraction();
    }
    setState(379);
    functionArgs();
    setState(380);
    match(bapelParser::ARROW);
    setState(381);
    type_();
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- ScopeBlockContext ------------------------------------------------------------------

bapelParser::ScopeBlockContext::ScopeBlockContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::ScopeBlockContext::SCOPE() {
  return getToken(bapelParser::SCOPE, 0);
}

bapelParser::TypeAbstractionContext* bapelParser::ScopeBlockContext::typeAbstraction() {
  return getRuleContext<bapelParser::TypeAbstractionContext>(0);
}

tree::TerminalNode* bapelParser::ScopeBlockContext::LBRACE() {
  return getToken(bapelParser::LBRACE, 0);
}

tree::TerminalNode* bapelParser::ScopeBlockContext::RBRACE() {
  return getToken(bapelParser::RBRACE, 0);
}

bapelParser::FunctionArgsContext* bapelParser::ScopeBlockContext::functionArgs() {
  return getRuleContext<bapelParser::FunctionArgsContext>(0);
}

std::vector<bapelParser::SourceContext *> bapelParser::ScopeBlockContext::source() {
  return getRuleContexts<bapelParser::SourceContext>();
}

bapelParser::SourceContext* bapelParser::ScopeBlockContext::source(size_t i) {
  return getRuleContext<bapelParser::SourceContext>(i);
}


size_t bapelParser::ScopeBlockContext::getRuleIndex() const {
  return bapelParser::RuleScopeBlock;
}


antlrcpp::Any bapelParser::ScopeBlockContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitScopeBlock(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::ScopeBlockContext* bapelParser::scopeBlock() {
  ScopeBlockContext *_localctx = _tracker.createInstance<ScopeBlockContext>(_ctx, getState());
  enterRule(_localctx, 34, bapelParser::RuleScopeBlock);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(383);
    match(bapelParser::SCOPE);
    setState(384);
    typeAbstraction();
    setState(386);
    _errHandler->sync(this);

    _la = _input->LA(1);
    if (_la == bapelParser::LPAREN) {
      setState(385);
      functionArgs();
    }
    setState(388);
    match(bapelParser::LBRACE);
    setState(392);
    _errHandler->sync(this);
    _la = _input->LA(1);
    while ((((_la & ~ 0x3fULL) == 0) &&
      ((1ULL << _la) & ((1ULL << bapelParser::PUB)
      | (1ULL << bapelParser::DECL)
      | (1ULL << bapelParser::FN)
      | (1ULL << bapelParser::TYPE)
      | (1ULL << bapelParser::SCOPE)
      | (1ULL << bapelParser::TRAIT)
      | (1ULL << bapelParser::IMPL)
      | (1ULL << bapelParser::EXTERN))) != 0)) {
      setState(389);
      source();
      setState(394);
      _errHandler->sync(this);
      _la = _input->LA(1);
    }
    setState(395);
    match(bapelParser::RBRACE);
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- TraitDeclContext ------------------------------------------------------------------

bapelParser::TraitDeclContext::TraitDeclContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::TraitDeclContext::TRAIT() {
  return getToken(bapelParser::TRAIT, 0);
}

bapelParser::IdContext* bapelParser::TraitDeclContext::id() {
  return getRuleContext<bapelParser::IdContext>(0);
}

tree::TerminalNode* bapelParser::TraitDeclContext::LBRACE() {
  return getToken(bapelParser::LBRACE, 0);
}

tree::TerminalNode* bapelParser::TraitDeclContext::RBRACE() {
  return getToken(bapelParser::RBRACE, 0);
}

bapelParser::TypeAbstractionContext* bapelParser::TraitDeclContext::typeAbstraction() {
  return getRuleContext<bapelParser::TypeAbstractionContext>(0);
}

std::vector<bapelParser::TraitMethodContext *> bapelParser::TraitDeclContext::traitMethod() {
  return getRuleContexts<bapelParser::TraitMethodContext>();
}

bapelParser::TraitMethodContext* bapelParser::TraitDeclContext::traitMethod(size_t i) {
  return getRuleContext<bapelParser::TraitMethodContext>(i);
}


size_t bapelParser::TraitDeclContext::getRuleIndex() const {
  return bapelParser::RuleTraitDecl;
}


antlrcpp::Any bapelParser::TraitDeclContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitTraitDecl(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::TraitDeclContext* bapelParser::traitDecl() {
  TraitDeclContext *_localctx = _tracker.createInstance<TraitDeclContext>(_ctx, getState());
  enterRule(_localctx, 36, bapelParser::RuleTraitDecl);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(397);
    match(bapelParser::TRAIT);
    setState(398);
    id();
    setState(400);
    _errHandler->sync(this);

    _la = _input->LA(1);
    if (_la == bapelParser::LBRACKET) {
      setState(399);
      typeAbstraction();
    }
    setState(402);
    match(bapelParser::LBRACE);
    setState(406);
    _errHandler->sync(this);
    _la = _input->LA(1);
    while (_la == bapelParser::FN) {
      setState(403);
      traitMethod();
      setState(408);
      _errHandler->sync(this);
      _la = _input->LA(1);
    }
    setState(409);
    match(bapelParser::RBRACE);
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- TraitMethodContext ------------------------------------------------------------------

bapelParser::TraitMethodContext::TraitMethodContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::TraitMethodContext::FN() {
  return getToken(bapelParser::FN, 0);
}

bapelParser::IdContext* bapelParser::TraitMethodContext::id() {
  return getRuleContext<bapelParser::IdContext>(0);
}

bapelParser::FunctionArgsContext* bapelParser::TraitMethodContext::functionArgs() {
  return getRuleContext<bapelParser::FunctionArgsContext>(0);
}

tree::TerminalNode* bapelParser::TraitMethodContext::ARROW() {
  return getToken(bapelParser::ARROW, 0);
}

bapelParser::Type_Context* bapelParser::TraitMethodContext::type_() {
  return getRuleContext<bapelParser::Type_Context>(0);
}

bapelParser::TypeAbstractionContext* bapelParser::TraitMethodContext::typeAbstraction() {
  return getRuleContext<bapelParser::TypeAbstractionContext>(0);
}


size_t bapelParser::TraitMethodContext::getRuleIndex() const {
  return bapelParser::RuleTraitMethod;
}


antlrcpp::Any bapelParser::TraitMethodContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitTraitMethod(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::TraitMethodContext* bapelParser::traitMethod() {
  TraitMethodContext *_localctx = _tracker.createInstance<TraitMethodContext>(_ctx, getState());
  enterRule(_localctx, 38, bapelParser::RuleTraitMethod);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(411);
    match(bapelParser::FN);
    setState(412);
    id();
    setState(414);
    _errHandler->sync(this);

    _la = _input->LA(1);
    if (_la == bapelParser::LBRACKET) {
      setState(413);
      typeAbstraction();
    }
    setState(416);
    functionArgs();
    setState(417);
    match(bapelParser::ARROW);
    setState(418);
    type_();
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- ImplBlockContext ------------------------------------------------------------------

bapelParser::ImplBlockContext::ImplBlockContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}


size_t bapelParser::ImplBlockContext::getRuleIndex() const {
  return bapelParser::RuleImplBlock;
}

void bapelParser::ImplBlockContext::copyFrom(ImplBlockContext *ctx) {
  ParserRuleContext::copyFrom(ctx);
}

//----------------- InherentImplContext ------------------------------------------------------------------

tree::TerminalNode* bapelParser::InherentImplContext::IMPL() {
  return getToken(bapelParser::IMPL, 0);
}

bapelParser::Type_Context* bapelParser::InherentImplContext::type_() {
  return getRuleContext<bapelParser::Type_Context>(0);
}

tree::TerminalNode* bapelParser::InherentImplContext::LBRACE() {
  return getToken(bapelParser::LBRACE, 0);
}

tree::TerminalNode* bapelParser::InherentImplContext::RBRACE() {
  return getToken(bapelParser::RBRACE, 0);
}

bapelParser::TypeAbstractionContext* bapelParser::InherentImplContext::typeAbstraction() {
  return getRuleContext<bapelParser::TypeAbstractionContext>(0);
}

std::vector<bapelParser::FunctionNoExportContext *> bapelParser::InherentImplContext::functionNoExport() {
  return getRuleContexts<bapelParser::FunctionNoExportContext>();
}

bapelParser::FunctionNoExportContext* bapelParser::InherentImplContext::functionNoExport(size_t i) {
  return getRuleContext<bapelParser::FunctionNoExportContext>(i);
}

bapelParser::InherentImplContext::InherentImplContext(ImplBlockContext *ctx) { copyFrom(ctx); }


antlrcpp::Any bapelParser::InherentImplContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitInherentImpl(this);
  else
    return visitor->visitChildren(this);
}
//----------------- TraitImplContext ------------------------------------------------------------------

tree::TerminalNode* bapelParser::TraitImplContext::IMPL() {
  return getToken(bapelParser::IMPL, 0);
}

std::vector<bapelParser::Type_Context *> bapelParser::TraitImplContext::type_() {
  return getRuleContexts<bapelParser::Type_Context>();
}

bapelParser::Type_Context* bapelParser::TraitImplContext::type_(size_t i) {
  return getRuleContext<bapelParser::Type_Context>(i);
}

tree::TerminalNode* bapelParser::TraitImplContext::FOR() {
  return getToken(bapelParser::FOR, 0);
}

tree::TerminalNode* bapelParser::TraitImplContext::LBRACE() {
  return getToken(bapelParser::LBRACE, 0);
}

tree::TerminalNode* bapelParser::TraitImplContext::RBRACE() {
  return getToken(bapelParser::RBRACE, 0);
}

bapelParser::TypeAbstractionContext* bapelParser::TraitImplContext::typeAbstraction() {
  return getRuleContext<bapelParser::TypeAbstractionContext>(0);
}

std::vector<bapelParser::FunctionNoExportContext *> bapelParser::TraitImplContext::functionNoExport() {
  return getRuleContexts<bapelParser::FunctionNoExportContext>();
}

bapelParser::FunctionNoExportContext* bapelParser::TraitImplContext::functionNoExport(size_t i) {
  return getRuleContext<bapelParser::FunctionNoExportContext>(i);
}

bapelParser::TraitImplContext::TraitImplContext(ImplBlockContext *ctx) { copyFrom(ctx); }


antlrcpp::Any bapelParser::TraitImplContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitTraitImpl(this);
  else
    return visitor->visitChildren(this);
}
bapelParser::ImplBlockContext* bapelParser::implBlock() {
  ImplBlockContext *_localctx = _tracker.createInstance<ImplBlockContext>(_ctx, getState());
  enterRule(_localctx, 40, bapelParser::RuleImplBlock);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    setState(450);
    _errHandler->sync(this);
    switch (getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 37, _ctx)) {
    case 1: {
      _localctx = dynamic_cast<ImplBlockContext *>(_tracker.createInstance<bapelParser::TraitImplContext>(_localctx));
      enterOuterAlt(_localctx, 1);
      setState(420);
      match(bapelParser::IMPL);
      setState(422);
      _errHandler->sync(this);

      switch (getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 33, _ctx)) {
      case 1: {
        setState(421);
        typeAbstraction();
        break;
      }

      default:
        break;
      }
      setState(424);
      type_();
      setState(425);
      match(bapelParser::FOR);
      setState(426);
      type_();
      setState(427);
      match(bapelParser::LBRACE);
      setState(431);
      _errHandler->sync(this);
      _la = _input->LA(1);
      while (_la == bapelParser::FN) {
        setState(428);
        functionNoExport();
        setState(433);
        _errHandler->sync(this);
        _la = _input->LA(1);
      }
      setState(434);
      match(bapelParser::RBRACE);
      break;
    }

    case 2: {
      _localctx = dynamic_cast<ImplBlockContext *>(_tracker.createInstance<bapelParser::InherentImplContext>(_localctx));
      enterOuterAlt(_localctx, 2);
      setState(436);
      match(bapelParser::IMPL);
      setState(438);
      _errHandler->sync(this);

      switch (getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 35, _ctx)) {
      case 1: {
        setState(437);
        typeAbstraction();
        break;
      }

      default:
        break;
      }
      setState(440);
      type_();
      setState(441);
      match(bapelParser::LBRACE);
      setState(445);
      _errHandler->sync(this);
      _la = _input->LA(1);
      while (_la == bapelParser::FN) {
        setState(442);
        functionNoExport();
        setState(447);
        _errHandler->sync(this);
        _la = _input->LA(1);
      }
      setState(448);
      match(bapelParser::RBRACE);
      break;
    }

    default:
      break;
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- DeclNoExportContext ------------------------------------------------------------------

bapelParser::DeclNoExportContext::DeclNoExportContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

bapelParser::DeclNoTermContext* bapelParser::DeclNoExportContext::declNoTerm() {
  return getRuleContext<bapelParser::DeclNoTermContext>(0);
}

tree::TerminalNode* bapelParser::DeclNoExportContext::DECL() {
  return getToken(bapelParser::DECL, 0);
}

bapelParser::TermDeclContext* bapelParser::DeclNoExportContext::termDecl() {
  return getRuleContext<bapelParser::TermDeclContext>(0);
}

tree::TerminalNode* bapelParser::DeclNoExportContext::PUB() {
  return getToken(bapelParser::PUB, 0);
}


size_t bapelParser::DeclNoExportContext::getRuleIndex() const {
  return bapelParser::RuleDeclNoExport;
}


antlrcpp::Any bapelParser::DeclNoExportContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitDeclNoExport(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::DeclNoExportContext* bapelParser::declNoExport() {
  DeclNoExportContext *_localctx = _tracker.createInstance<DeclNoExportContext>(_ctx, getState());
  enterRule(_localctx, 42, bapelParser::RuleDeclNoExport);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    setState(457);
    _errHandler->sync(this);
    switch (getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 38, _ctx)) {
    case 1: {
      enterOuterAlt(_localctx, 1);
      setState(452);
      declNoTerm();
      break;
    }

    case 2: {
      enterOuterAlt(_localctx, 2);
      setState(453);
      match(bapelParser::DECL);
      setState(454);
      termDecl();
      break;
    }

    case 3: {
      enterOuterAlt(_localctx, 3);
      setState(455);
      match(bapelParser::PUB);
      setState(456);
      termDecl();
      break;
    }

    default:
      break;
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- FunctionNoExportContext ------------------------------------------------------------------

bapelParser::FunctionNoExportContext::FunctionNoExportContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::FunctionNoExportContext::FN() {
  return getToken(bapelParser::FN, 0);
}

bapelParser::IdContext* bapelParser::FunctionNoExportContext::id() {
  return getRuleContext<bapelParser::IdContext>(0);
}

bapelParser::FunctionArgsContext* bapelParser::FunctionNoExportContext::functionArgs() {
  return getRuleContext<bapelParser::FunctionArgsContext>(0);
}

tree::TerminalNode* bapelParser::FunctionNoExportContext::ARROW() {
  return getToken(bapelParser::ARROW, 0);
}

bapelParser::Type_Context* bapelParser::FunctionNoExportContext::type_() {
  return getRuleContext<bapelParser::Type_Context>(0);
}

bapelParser::BlockExprContext* bapelParser::FunctionNoExportContext::blockExpr() {
  return getRuleContext<bapelParser::BlockExprContext>(0);
}

bapelParser::TypeAbstractionContext* bapelParser::FunctionNoExportContext::typeAbstraction() {
  return getRuleContext<bapelParser::TypeAbstractionContext>(0);
}


size_t bapelParser::FunctionNoExportContext::getRuleIndex() const {
  return bapelParser::RuleFunctionNoExport;
}


antlrcpp::Any bapelParser::FunctionNoExportContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitFunctionNoExport(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::FunctionNoExportContext* bapelParser::functionNoExport() {
  FunctionNoExportContext *_localctx = _tracker.createInstance<FunctionNoExportContext>(_ctx, getState());
  enterRule(_localctx, 44, bapelParser::RuleFunctionNoExport);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(459);
    match(bapelParser::FN);
    setState(460);
    id();
    setState(462);
    _errHandler->sync(this);

    _la = _input->LA(1);
    if (_la == bapelParser::LBRACKET) {
      setState(461);
      typeAbstraction();
    }
    setState(464);
    functionArgs();
    setState(465);
    match(bapelParser::ARROW);
    setState(466);
    type_();
    setState(467);
    blockExpr();
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- FunctionArgsContext ------------------------------------------------------------------

bapelParser::FunctionArgsContext::FunctionArgsContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::FunctionArgsContext::LPAREN() {
  return getToken(bapelParser::LPAREN, 0);
}

tree::TerminalNode* bapelParser::FunctionArgsContext::RPAREN() {
  return getToken(bapelParser::RPAREN, 0);
}

std::vector<bapelParser::ArgContext *> bapelParser::FunctionArgsContext::arg() {
  return getRuleContexts<bapelParser::ArgContext>();
}

bapelParser::ArgContext* bapelParser::FunctionArgsContext::arg(size_t i) {
  return getRuleContext<bapelParser::ArgContext>(i);
}

std::vector<tree::TerminalNode *> bapelParser::FunctionArgsContext::COMMA() {
  return getTokens(bapelParser::COMMA);
}

tree::TerminalNode* bapelParser::FunctionArgsContext::COMMA(size_t i) {
  return getToken(bapelParser::COMMA, i);
}


size_t bapelParser::FunctionArgsContext::getRuleIndex() const {
  return bapelParser::RuleFunctionArgs;
}


antlrcpp::Any bapelParser::FunctionArgsContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitFunctionArgs(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::FunctionArgsContext* bapelParser::functionArgs() {
  FunctionArgsContext *_localctx = _tracker.createInstance<FunctionArgsContext>(_ctx, getState());
  enterRule(_localctx, 46, bapelParser::RuleFunctionArgs);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(469);
    match(bapelParser::LPAREN);
    setState(478);
    _errHandler->sync(this);

    _la = _input->LA(1);
    if (_la == bapelParser::IDENTIFIER) {
      setState(470);
      arg();
      setState(475);
      _errHandler->sync(this);
      _la = _input->LA(1);
      while (_la == bapelParser::COMMA) {
        setState(471);
        match(bapelParser::COMMA);
        setState(472);
        arg();
        setState(477);
        _errHandler->sync(this);
        _la = _input->LA(1);
      }
    }
    setState(480);
    match(bapelParser::RPAREN);
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- ArgContext ------------------------------------------------------------------

bapelParser::ArgContext::ArgContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::ArgContext::IDENTIFIER() {
  return getToken(bapelParser::IDENTIFIER, 0);
}

tree::TerminalNode* bapelParser::ArgContext::COLON() {
  return getToken(bapelParser::COLON, 0);
}

bapelParser::Type_Context* bapelParser::ArgContext::type_() {
  return getRuleContext<bapelParser::Type_Context>(0);
}


size_t bapelParser::ArgContext::getRuleIndex() const {
  return bapelParser::RuleArg;
}


antlrcpp::Any bapelParser::ArgContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitArg(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::ArgContext* bapelParser::arg() {
  ArgContext *_localctx = _tracker.createInstance<ArgContext>(_ctx, getState());
  enterRule(_localctx, 48, bapelParser::RuleArg);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(482);
    match(bapelParser::IDENTIFIER);
    setState(483);
    match(bapelParser::COLON);
    setState(484);
    type_();
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- DeclContext ------------------------------------------------------------------

bapelParser::DeclContext::DeclContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::DeclContext::PUB() {
  return getToken(bapelParser::PUB, 0);
}

bapelParser::UnexportedDeclContext* bapelParser::DeclContext::unexportedDecl() {
  return getRuleContext<bapelParser::UnexportedDeclContext>(0);
}


size_t bapelParser::DeclContext::getRuleIndex() const {
  return bapelParser::RuleDecl;
}


antlrcpp::Any bapelParser::DeclContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitDecl(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::DeclContext* bapelParser::decl() {
  DeclContext *_localctx = _tracker.createInstance<DeclContext>(_ctx, getState());
  enterRule(_localctx, 50, bapelParser::RuleDecl);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    setState(489);
    _errHandler->sync(this);
    switch (_input->LA(1)) {
      case bapelParser::PUB: {
        enterOuterAlt(_localctx, 1);
        setState(486);
        match(bapelParser::PUB);
        setState(487);
        unexportedDecl();
        break;
      }

      case bapelParser::TYPE:
      case bapelParser::LPAREN:
      case bapelParser::IDENTIFIER: {
        enterOuterAlt(_localctx, 2);
        setState(488);
        unexportedDecl();
        break;
      }

    default:
      throw NoViableAltException(this);
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- UnexportedDeclContext ------------------------------------------------------------------

bapelParser::UnexportedDeclContext::UnexportedDeclContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

bapelParser::TermDeclContext* bapelParser::UnexportedDeclContext::termDecl() {
  return getRuleContext<bapelParser::TermDeclContext>(0);
}

bapelParser::TypeDeclContext* bapelParser::UnexportedDeclContext::typeDecl() {
  return getRuleContext<bapelParser::TypeDeclContext>(0);
}


size_t bapelParser::UnexportedDeclContext::getRuleIndex() const {
  return bapelParser::RuleUnexportedDecl;
}


antlrcpp::Any bapelParser::UnexportedDeclContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitUnexportedDecl(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::UnexportedDeclContext* bapelParser::unexportedDecl() {
  UnexportedDeclContext *_localctx = _tracker.createInstance<UnexportedDeclContext>(_ctx, getState());
  enterRule(_localctx, 52, bapelParser::RuleUnexportedDecl);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    setState(493);
    _errHandler->sync(this);
    switch (_input->LA(1)) {
      case bapelParser::LPAREN:
      case bapelParser::IDENTIFIER: {
        enterOuterAlt(_localctx, 1);
        setState(491);
        termDecl();
        break;
      }

      case bapelParser::TYPE: {
        enterOuterAlt(_localctx, 2);
        setState(492);
        typeDecl();
        break;
      }

    default:
      throw NoViableAltException(this);
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- DeclNoTermContext ------------------------------------------------------------------

bapelParser::DeclNoTermContext::DeclNoTermContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::DeclNoTermContext::PUB() {
  return getToken(bapelParser::PUB, 0);
}

bapelParser::TypeDeclContext* bapelParser::DeclNoTermContext::typeDecl() {
  return getRuleContext<bapelParser::TypeDeclContext>(0);
}


size_t bapelParser::DeclNoTermContext::getRuleIndex() const {
  return bapelParser::RuleDeclNoTerm;
}


antlrcpp::Any bapelParser::DeclNoTermContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitDeclNoTerm(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::DeclNoTermContext* bapelParser::declNoTerm() {
  DeclNoTermContext *_localctx = _tracker.createInstance<DeclNoTermContext>(_ctx, getState());
  enterRule(_localctx, 54, bapelParser::RuleDeclNoTerm);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    setState(498);
    _errHandler->sync(this);
    switch (_input->LA(1)) {
      case bapelParser::PUB: {
        enterOuterAlt(_localctx, 1);
        setState(495);
        match(bapelParser::PUB);
        setState(496);
        typeDecl();
        break;
      }

      case bapelParser::TYPE: {
        enterOuterAlt(_localctx, 2);
        setState(497);
        typeDecl();
        break;
      }

    default:
      throw NoViableAltException(this);
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- TermDeclContext ------------------------------------------------------------------

bapelParser::TermDeclContext::TermDeclContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

bapelParser::IdContext* bapelParser::TermDeclContext::id() {
  return getRuleContext<bapelParser::IdContext>(0);
}

tree::TerminalNode* bapelParser::TermDeclContext::COLON() {
  return getToken(bapelParser::COLON, 0);
}

bapelParser::Type_Context* bapelParser::TermDeclContext::type_() {
  return getRuleContext<bapelParser::Type_Context>(0);
}


size_t bapelParser::TermDeclContext::getRuleIndex() const {
  return bapelParser::RuleTermDecl;
}


antlrcpp::Any bapelParser::TermDeclContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitTermDecl(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::TermDeclContext* bapelParser::termDecl() {
  TermDeclContext *_localctx = _tracker.createInstance<TermDeclContext>(_ctx, getState());
  enterRule(_localctx, 56, bapelParser::RuleTermDecl);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(500);
    id();
    setState(501);
    match(bapelParser::COLON);
    setState(502);
    type_();
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- TypeDeclContext ------------------------------------------------------------------

bapelParser::TypeDeclContext::TypeDeclContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::TypeDeclContext::TYPE() {
  return getToken(bapelParser::TYPE, 0);
}

bapelParser::IdContext* bapelParser::TypeDeclContext::id() {
  return getRuleContext<bapelParser::IdContext>(0);
}

bapelParser::TypeAbstractionContext* bapelParser::TypeDeclContext::typeAbstraction() {
  return getRuleContext<bapelParser::TypeAbstractionContext>(0);
}

tree::TerminalNode* bapelParser::TypeDeclContext::ASSIGN() {
  return getToken(bapelParser::ASSIGN, 0);
}

bapelParser::Type_Context* bapelParser::TypeDeclContext::type_() {
  return getRuleContext<bapelParser::Type_Context>(0);
}


size_t bapelParser::TypeDeclContext::getRuleIndex() const {
  return bapelParser::RuleTypeDecl;
}


antlrcpp::Any bapelParser::TypeDeclContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitTypeDecl(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::TypeDeclContext* bapelParser::typeDecl() {
  TypeDeclContext *_localctx = _tracker.createInstance<TypeDeclContext>(_ctx, getState());
  enterRule(_localctx, 58, bapelParser::RuleTypeDecl);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(504);
    match(bapelParser::TYPE);
    setState(505);
    id();
    setState(507);
    _errHandler->sync(this);

    _la = _input->LA(1);
    if (_la == bapelParser::LBRACKET) {
      setState(506);
      typeAbstraction();
    }
    setState(511);
    _errHandler->sync(this);

    _la = _input->LA(1);
    if (_la == bapelParser::ASSIGN) {
      setState(509);
      match(bapelParser::ASSIGN);
      setState(510);
      type_();
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- TypeAbstractionContext ------------------------------------------------------------------

bapelParser::TypeAbstractionContext::TypeAbstractionContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::TypeAbstractionContext::LBRACKET() {
  return getToken(bapelParser::LBRACKET, 0);
}

std::vector<bapelParser::BoundedTvarContext *> bapelParser::TypeAbstractionContext::boundedTvar() {
  return getRuleContexts<bapelParser::BoundedTvarContext>();
}

bapelParser::BoundedTvarContext* bapelParser::TypeAbstractionContext::boundedTvar(size_t i) {
  return getRuleContext<bapelParser::BoundedTvarContext>(i);
}

tree::TerminalNode* bapelParser::TypeAbstractionContext::RBRACKET() {
  return getToken(bapelParser::RBRACKET, 0);
}

std::vector<tree::TerminalNode *> bapelParser::TypeAbstractionContext::COMMA() {
  return getTokens(bapelParser::COMMA);
}

tree::TerminalNode* bapelParser::TypeAbstractionContext::COMMA(size_t i) {
  return getToken(bapelParser::COMMA, i);
}


size_t bapelParser::TypeAbstractionContext::getRuleIndex() const {
  return bapelParser::RuleTypeAbstraction;
}


antlrcpp::Any bapelParser::TypeAbstractionContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitTypeAbstraction(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::TypeAbstractionContext* bapelParser::typeAbstraction() {
  TypeAbstractionContext *_localctx = _tracker.createInstance<TypeAbstractionContext>(_ctx, getState());
  enterRule(_localctx, 60, bapelParser::RuleTypeAbstraction);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(513);
    match(bapelParser::LBRACKET);
    setState(514);
    boundedTvar();
    setState(519);
    _errHandler->sync(this);
    _la = _input->LA(1);
    while (_la == bapelParser::COMMA) {
      setState(515);
      match(bapelParser::COMMA);
      setState(516);
      boundedTvar();
      setState(521);
      _errHandler->sync(this);
      _la = _input->LA(1);
    }
    setState(522);
    match(bapelParser::RBRACKET);
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- BoundedTvarContext ------------------------------------------------------------------

bapelParser::BoundedTvarContext::BoundedTvarContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

bapelParser::TvarContext* bapelParser::BoundedTvarContext::tvar() {
  return getRuleContext<bapelParser::TvarContext>(0);
}

tree::TerminalNode* bapelParser::BoundedTvarContext::COLON() {
  return getToken(bapelParser::COLON, 0);
}

bapelParser::TraitBoundContext* bapelParser::BoundedTvarContext::traitBound() {
  return getRuleContext<bapelParser::TraitBoundContext>(0);
}


size_t bapelParser::BoundedTvarContext::getRuleIndex() const {
  return bapelParser::RuleBoundedTvar;
}


antlrcpp::Any bapelParser::BoundedTvarContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitBoundedTvar(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::BoundedTvarContext* bapelParser::boundedTvar() {
  BoundedTvarContext *_localctx = _tracker.createInstance<BoundedTvarContext>(_ctx, getState());
  enterRule(_localctx, 62, bapelParser::RuleBoundedTvar);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(524);
    tvar();
    setState(527);
    _errHandler->sync(this);

    _la = _input->LA(1);
    if (_la == bapelParser::COLON) {
      setState(525);
      match(bapelParser::COLON);
      setState(526);
      traitBound();
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- TvarContext ------------------------------------------------------------------

bapelParser::TvarContext::TvarContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::TvarContext::SINGLE_QUOTE() {
  return getToken(bapelParser::SINGLE_QUOTE, 0);
}

tree::TerminalNode* bapelParser::TvarContext::IDENTIFIER() {
  return getToken(bapelParser::IDENTIFIER, 0);
}


size_t bapelParser::TvarContext::getRuleIndex() const {
  return bapelParser::RuleTvar;
}


antlrcpp::Any bapelParser::TvarContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitTvar(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::TvarContext* bapelParser::tvar() {
  TvarContext *_localctx = _tracker.createInstance<TvarContext>(_ctx, getState());
  enterRule(_localctx, 64, bapelParser::RuleTvar);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(529);
    match(bapelParser::SINGLE_QUOTE);
    setState(530);
    match(bapelParser::IDENTIFIER);
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- TraitBoundContext ------------------------------------------------------------------

bapelParser::TraitBoundContext::TraitBoundContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

std::vector<bapelParser::Type_Context *> bapelParser::TraitBoundContext::type_() {
  return getRuleContexts<bapelParser::Type_Context>();
}

bapelParser::Type_Context* bapelParser::TraitBoundContext::type_(size_t i) {
  return getRuleContext<bapelParser::Type_Context>(i);
}

std::vector<tree::TerminalNode *> bapelParser::TraitBoundContext::PLUS() {
  return getTokens(bapelParser::PLUS);
}

tree::TerminalNode* bapelParser::TraitBoundContext::PLUS(size_t i) {
  return getToken(bapelParser::PLUS, i);
}


size_t bapelParser::TraitBoundContext::getRuleIndex() const {
  return bapelParser::RuleTraitBound;
}


antlrcpp::Any bapelParser::TraitBoundContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitTraitBound(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::TraitBoundContext* bapelParser::traitBound() {
  TraitBoundContext *_localctx = _tracker.createInstance<TraitBoundContext>(_ctx, getState());
  enterRule(_localctx, 66, bapelParser::RuleTraitBound);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(532);
    type_();
    setState(537);
    _errHandler->sync(this);
    _la = _input->LA(1);
    while (_la == bapelParser::PLUS) {
      setState(533);
      match(bapelParser::PLUS);
      setState(534);
      type_();
      setState(539);
      _errHandler->sync(this);
      _la = _input->LA(1);
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- Type_Context ------------------------------------------------------------------

bapelParser::Type_Context::Type_Context(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

bapelParser::ForallTypeContext* bapelParser::Type_Context::forallType() {
  return getRuleContext<bapelParser::ForallTypeContext>(0);
}


size_t bapelParser::Type_Context::getRuleIndex() const {
  return bapelParser::RuleType_;
}


antlrcpp::Any bapelParser::Type_Context::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitType_(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::Type_Context* bapelParser::type_() {
  Type_Context *_localctx = _tracker.createInstance<Type_Context>(_ctx, getState());
  enterRule(_localctx, 68, bapelParser::RuleType_);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(540);
    forallType();
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- ForallTypeContext ------------------------------------------------------------------

bapelParser::ForallTypeContext::ForallTypeContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::ForallTypeContext::FORALL() {
  return getToken(bapelParser::FORALL, 0);
}

bapelParser::TypeAbstractionContext* bapelParser::ForallTypeContext::typeAbstraction() {
  return getRuleContext<bapelParser::TypeAbstractionContext>(0);
}

bapelParser::FunctionTypeContext* bapelParser::ForallTypeContext::functionType() {
  return getRuleContext<bapelParser::FunctionTypeContext>(0);
}


size_t bapelParser::ForallTypeContext::getRuleIndex() const {
  return bapelParser::RuleForallType;
}


antlrcpp::Any bapelParser::ForallTypeContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitForallType(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::ForallTypeContext* bapelParser::forallType() {
  ForallTypeContext *_localctx = _tracker.createInstance<ForallTypeContext>(_ctx, getState());
  enterRule(_localctx, 70, bapelParser::RuleForallType);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    setState(547);
    _errHandler->sync(this);
    switch (_input->LA(1)) {
      case bapelParser::FORALL: {
        enterOuterAlt(_localctx, 1);
        setState(542);
        match(bapelParser::FORALL);
        setState(543);
        typeAbstraction();
        setState(544);
        functionType();
        break;
      }

      case bapelParser::STRUCT:
      case bapelParser::VARIANT:
      case bapelParser::AMP:
      case bapelParser::LPAREN:
      case bapelParser::LBRACKET:
      case bapelParser::SINGLE_QUOTE:
      case bapelParser::IDENTIFIER: {
        enterOuterAlt(_localctx, 2);
        setState(546);
        functionType();
        break;
      }

    default:
      throw NoViableAltException(this);
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- FunctionTypeContext ------------------------------------------------------------------

bapelParser::FunctionTypeContext::FunctionTypeContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

bapelParser::PtrTypeContext* bapelParser::FunctionTypeContext::ptrType() {
  return getRuleContext<bapelParser::PtrTypeContext>(0);
}

tree::TerminalNode* bapelParser::FunctionTypeContext::ARROW() {
  return getToken(bapelParser::ARROW, 0);
}

bapelParser::FunctionTypeContext* bapelParser::FunctionTypeContext::functionType() {
  return getRuleContext<bapelParser::FunctionTypeContext>(0);
}


size_t bapelParser::FunctionTypeContext::getRuleIndex() const {
  return bapelParser::RuleFunctionType;
}


antlrcpp::Any bapelParser::FunctionTypeContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitFunctionType(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::FunctionTypeContext* bapelParser::functionType() {
  FunctionTypeContext *_localctx = _tracker.createInstance<FunctionTypeContext>(_ctx, getState());
  enterRule(_localctx, 72, bapelParser::RuleFunctionType);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(549);
    ptrType();
    setState(552);
    _errHandler->sync(this);

    _la = _input->LA(1);
    if (_la == bapelParser::ARROW) {
      setState(550);
      match(bapelParser::ARROW);
      setState(551);
      functionType();
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- PtrTypeContext ------------------------------------------------------------------

bapelParser::PtrTypeContext::PtrTypeContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::PtrTypeContext::AMP() {
  return getToken(bapelParser::AMP, 0);
}

bapelParser::PtrTypeContext* bapelParser::PtrTypeContext::ptrType() {
  return getRuleContext<bapelParser::PtrTypeContext>(0);
}

bapelParser::AppTypeContext* bapelParser::PtrTypeContext::appType() {
  return getRuleContext<bapelParser::AppTypeContext>(0);
}


size_t bapelParser::PtrTypeContext::getRuleIndex() const {
  return bapelParser::RulePtrType;
}


antlrcpp::Any bapelParser::PtrTypeContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitPtrType(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::PtrTypeContext* bapelParser::ptrType() {
  PtrTypeContext *_localctx = _tracker.createInstance<PtrTypeContext>(_ctx, getState());
  enterRule(_localctx, 74, bapelParser::RulePtrType);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    setState(557);
    _errHandler->sync(this);
    switch (_input->LA(1)) {
      case bapelParser::AMP: {
        enterOuterAlt(_localctx, 1);
        setState(554);
        match(bapelParser::AMP);
        setState(555);
        ptrType();
        break;
      }

      case bapelParser::STRUCT:
      case bapelParser::VARIANT:
      case bapelParser::LPAREN:
      case bapelParser::LBRACKET:
      case bapelParser::SINGLE_QUOTE:
      case bapelParser::IDENTIFIER: {
        enterOuterAlt(_localctx, 2);
        setState(556);
        appType(0);
        break;
      }

    default:
      throw NoViableAltException(this);
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- AppTypeContext ------------------------------------------------------------------

bapelParser::AppTypeContext::AppTypeContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

bapelParser::PrimaryTypeContext* bapelParser::AppTypeContext::primaryType() {
  return getRuleContext<bapelParser::PrimaryTypeContext>(0);
}

bapelParser::AppTypeContext* bapelParser::AppTypeContext::appType() {
  return getRuleContext<bapelParser::AppTypeContext>(0);
}


size_t bapelParser::AppTypeContext::getRuleIndex() const {
  return bapelParser::RuleAppType;
}


antlrcpp::Any bapelParser::AppTypeContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitAppType(this);
  else
    return visitor->visitChildren(this);
}


bapelParser::AppTypeContext* bapelParser::appType() {
   return appType(0);
}

bapelParser::AppTypeContext* bapelParser::appType(int precedence) {
  ParserRuleContext *parentContext = _ctx;
  size_t parentState = getState();
  bapelParser::AppTypeContext *_localctx = _tracker.createInstance<AppTypeContext>(_ctx, parentState);
  bapelParser::AppTypeContext *previousContext = _localctx;
  (void)previousContext; // Silence compiler, in case the context is not used by generated code.
  size_t startState = 76;
  enterRecursionRule(_localctx, 76, bapelParser::RuleAppType, precedence);

    

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    unrollRecursionContexts(parentContext);
  });
  try {
    size_t alt;
    enterOuterAlt(_localctx, 1);
    setState(560);
    primaryType();
    _ctx->stop = _input->LT(-1);
    setState(566);
    _errHandler->sync(this);
    alt = getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 53, _ctx);
    while (alt != 2 && alt != atn::ATN::INVALID_ALT_NUMBER) {
      if (alt == 1) {
        if (!_parseListeners.empty())
          triggerExitRuleEvent();
        previousContext = _localctx;
        _localctx = _tracker.createInstance<AppTypeContext>(parentContext, parentState);
        pushNewRecursionContext(_localctx, startState, RuleAppType);
        setState(562);

        if (!(precpred(_ctx, 2))) throw FailedPredicateException(this, "precpred(_ctx, 2)");
        setState(563);
        primaryType(); 
      }
      setState(568);
      _errHandler->sync(this);
      alt = getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 53, _ctx);
    }
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }
  return _localctx;
}

//----------------- PrimaryTypeContext ------------------------------------------------------------------

bapelParser::PrimaryTypeContext::PrimaryTypeContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

bapelParser::ArrayTypeContext* bapelParser::PrimaryTypeContext::arrayType() {
  return getRuleContext<bapelParser::ArrayTypeContext>(0);
}

bapelParser::StructTypeContext* bapelParser::PrimaryTypeContext::structType() {
  return getRuleContext<bapelParser::StructTypeContext>(0);
}

bapelParser::TupleTypeContext* bapelParser::PrimaryTypeContext::tupleType() {
  return getRuleContext<bapelParser::TupleTypeContext>(0);
}

bapelParser::VariantTypeContext* bapelParser::PrimaryTypeContext::variantType() {
  return getRuleContext<bapelParser::VariantTypeContext>(0);
}

bapelParser::RegionPtrTypeContext* bapelParser::PrimaryTypeContext::regionPtrType() {
  return getRuleContext<bapelParser::RegionPtrTypeContext>(0);
}

tree::TerminalNode* bapelParser::PrimaryTypeContext::SINGLE_QUOTE() {
  return getToken(bapelParser::SINGLE_QUOTE, 0);
}

tree::TerminalNode* bapelParser::PrimaryTypeContext::IDENTIFIER() {
  return getToken(bapelParser::IDENTIFIER, 0);
}

bapelParser::IdContext* bapelParser::PrimaryTypeContext::id() {
  return getRuleContext<bapelParser::IdContext>(0);
}


size_t bapelParser::PrimaryTypeContext::getRuleIndex() const {
  return bapelParser::RulePrimaryType;
}


antlrcpp::Any bapelParser::PrimaryTypeContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitPrimaryType(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::PrimaryTypeContext* bapelParser::primaryType() {
  PrimaryTypeContext *_localctx = _tracker.createInstance<PrimaryTypeContext>(_ctx, getState());
  enterRule(_localctx, 78, bapelParser::RulePrimaryType);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    setState(577);
    _errHandler->sync(this);
    switch (getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 54, _ctx)) {
    case 1: {
      enterOuterAlt(_localctx, 1);
      setState(569);
      arrayType();
      break;
    }

    case 2: {
      enterOuterAlt(_localctx, 2);
      setState(570);
      structType();
      break;
    }

    case 3: {
      enterOuterAlt(_localctx, 3);
      setState(571);
      tupleType();
      break;
    }

    case 4: {
      enterOuterAlt(_localctx, 4);
      setState(572);
      variantType();
      break;
    }

    case 5: {
      enterOuterAlt(_localctx, 5);
      setState(573);
      regionPtrType();
      break;
    }

    case 6: {
      enterOuterAlt(_localctx, 6);
      setState(574);
      match(bapelParser::SINGLE_QUOTE);
      setState(575);
      match(bapelParser::IDENTIFIER);
      break;
    }

    case 7: {
      enterOuterAlt(_localctx, 7);
      setState(576);
      id();
      break;
    }

    default:
      break;
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- RegionPtrTypeContext ------------------------------------------------------------------

bapelParser::RegionPtrTypeContext::RegionPtrTypeContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::RegionPtrTypeContext::DOT() {
  return getToken(bapelParser::DOT, 0);
}

std::vector<tree::TerminalNode *> bapelParser::RegionPtrTypeContext::IDENTIFIER() {
  return getTokens(bapelParser::IDENTIFIER);
}

tree::TerminalNode* bapelParser::RegionPtrTypeContext::IDENTIFIER(size_t i) {
  return getToken(bapelParser::IDENTIFIER, i);
}

tree::TerminalNode* bapelParser::RegionPtrTypeContext::SINGLE_QUOTE() {
  return getToken(bapelParser::SINGLE_QUOTE, 0);
}


size_t bapelParser::RegionPtrTypeContext::getRuleIndex() const {
  return bapelParser::RuleRegionPtrType;
}


antlrcpp::Any bapelParser::RegionPtrTypeContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitRegionPtrType(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::RegionPtrTypeContext* bapelParser::regionPtrType() {
  RegionPtrTypeContext *_localctx = _tracker.createInstance<RegionPtrTypeContext>(_ctx, getState());
  enterRule(_localctx, 80, bapelParser::RuleRegionPtrType);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(582);
    _errHandler->sync(this);
    switch (_input->LA(1)) {
      case bapelParser::SINGLE_QUOTE: {
        setState(579);
        match(bapelParser::SINGLE_QUOTE);
        setState(580);
        match(bapelParser::IDENTIFIER);
        break;
      }

      case bapelParser::IDENTIFIER: {
        setState(581);
        match(bapelParser::IDENTIFIER);
        break;
      }

    default:
      throw NoViableAltException(this);
    }
    setState(584);
    match(bapelParser::DOT);
    setState(585);
    match(bapelParser::IDENTIFIER);
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- ArrayTypeContext ------------------------------------------------------------------

bapelParser::ArrayTypeContext::ArrayTypeContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::ArrayTypeContext::LBRACKET() {
  return getToken(bapelParser::LBRACKET, 0);
}

bapelParser::Type_Context* bapelParser::ArrayTypeContext::type_() {
  return getRuleContext<bapelParser::Type_Context>(0);
}

tree::TerminalNode* bapelParser::ArrayTypeContext::RBRACKET() {
  return getToken(bapelParser::RBRACKET, 0);
}

tree::TerminalNode* bapelParser::ArrayTypeContext::COMMA() {
  return getToken(bapelParser::COMMA, 0);
}

tree::TerminalNode* bapelParser::ArrayTypeContext::INT_LITERAL() {
  return getToken(bapelParser::INT_LITERAL, 0);
}

tree::TerminalNode* bapelParser::ArrayTypeContext::MINUS() {
  return getToken(bapelParser::MINUS, 0);
}


size_t bapelParser::ArrayTypeContext::getRuleIndex() const {
  return bapelParser::RuleArrayType;
}


antlrcpp::Any bapelParser::ArrayTypeContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitArrayType(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::ArrayTypeContext* bapelParser::arrayType() {
  ArrayTypeContext *_localctx = _tracker.createInstance<ArrayTypeContext>(_ctx, getState());
  enterRule(_localctx, 82, bapelParser::RuleArrayType);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(587);
    match(bapelParser::LBRACKET);
    setState(588);
    type_();
    setState(594);
    _errHandler->sync(this);

    _la = _input->LA(1);
    if (_la == bapelParser::COMMA) {
      setState(589);
      match(bapelParser::COMMA);
      setState(591);
      _errHandler->sync(this);

      _la = _input->LA(1);
      if (_la == bapelParser::MINUS) {
        setState(590);
        match(bapelParser::MINUS);
      }
      setState(593);
      match(bapelParser::INT_LITERAL);
    }
    setState(596);
    match(bapelParser::RBRACKET);
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- StructTypeContext ------------------------------------------------------------------

bapelParser::StructTypeContext::StructTypeContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::StructTypeContext::STRUCT() {
  return getToken(bapelParser::STRUCT, 0);
}

tree::TerminalNode* bapelParser::StructTypeContext::LBRACE() {
  return getToken(bapelParser::LBRACE, 0);
}

tree::TerminalNode* bapelParser::StructTypeContext::RBRACE() {
  return getToken(bapelParser::RBRACE, 0);
}

bapelParser::FieldsContext* bapelParser::StructTypeContext::fields() {
  return getRuleContext<bapelParser::FieldsContext>(0);
}

tree::TerminalNode* bapelParser::StructTypeContext::COMMA() {
  return getToken(bapelParser::COMMA, 0);
}


size_t bapelParser::StructTypeContext::getRuleIndex() const {
  return bapelParser::RuleStructType;
}


antlrcpp::Any bapelParser::StructTypeContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitStructType(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::StructTypeContext* bapelParser::structType() {
  StructTypeContext *_localctx = _tracker.createInstance<StructTypeContext>(_ctx, getState());
  enterRule(_localctx, 84, bapelParser::RuleStructType);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(598);
    match(bapelParser::STRUCT);
    setState(599);
    match(bapelParser::LBRACE);
    setState(604);
    _errHandler->sync(this);

    _la = _input->LA(1);
    if (_la == bapelParser::LPAREN

    || _la == bapelParser::IDENTIFIER) {
      setState(600);
      fields();

      setState(602);
      _errHandler->sync(this);

      _la = _input->LA(1);
      if (_la == bapelParser::COMMA) {
        setState(601);
        match(bapelParser::COMMA);
      }
    }
    setState(606);
    match(bapelParser::RBRACE);
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- FieldsContext ------------------------------------------------------------------

bapelParser::FieldsContext::FieldsContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

std::vector<bapelParser::FieldContext *> bapelParser::FieldsContext::field() {
  return getRuleContexts<bapelParser::FieldContext>();
}

bapelParser::FieldContext* bapelParser::FieldsContext::field(size_t i) {
  return getRuleContext<bapelParser::FieldContext>(i);
}

std::vector<tree::TerminalNode *> bapelParser::FieldsContext::COMMA() {
  return getTokens(bapelParser::COMMA);
}

tree::TerminalNode* bapelParser::FieldsContext::COMMA(size_t i) {
  return getToken(bapelParser::COMMA, i);
}


size_t bapelParser::FieldsContext::getRuleIndex() const {
  return bapelParser::RuleFields;
}


antlrcpp::Any bapelParser::FieldsContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitFields(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::FieldsContext* bapelParser::fields() {
  FieldsContext *_localctx = _tracker.createInstance<FieldsContext>(_ctx, getState());
  enterRule(_localctx, 86, bapelParser::RuleFields);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    size_t alt;
    enterOuterAlt(_localctx, 1);
    setState(608);
    field();
    setState(613);
    _errHandler->sync(this);
    alt = getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 60, _ctx);
    while (alt != 2 && alt != atn::ATN::INVALID_ALT_NUMBER) {
      if (alt == 1) {
        setState(609);
        match(bapelParser::COMMA);
        setState(610);
        field(); 
      }
      setState(615);
      _errHandler->sync(this);
      alt = getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 60, _ctx);
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- FieldContext ------------------------------------------------------------------

bapelParser::FieldContext::FieldContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

bapelParser::IdContext* bapelParser::FieldContext::id() {
  return getRuleContext<bapelParser::IdContext>(0);
}

tree::TerminalNode* bapelParser::FieldContext::COLON() {
  return getToken(bapelParser::COLON, 0);
}

bapelParser::Type_Context* bapelParser::FieldContext::type_() {
  return getRuleContext<bapelParser::Type_Context>(0);
}


size_t bapelParser::FieldContext::getRuleIndex() const {
  return bapelParser::RuleField;
}


antlrcpp::Any bapelParser::FieldContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitField(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::FieldContext* bapelParser::field() {
  FieldContext *_localctx = _tracker.createInstance<FieldContext>(_ctx, getState());
  enterRule(_localctx, 88, bapelParser::RuleField);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(616);
    id();
    setState(617);
    match(bapelParser::COLON);
    setState(618);
    type_();
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- TupleTypeContext ------------------------------------------------------------------

bapelParser::TupleTypeContext::TupleTypeContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::TupleTypeContext::LPAREN() {
  return getToken(bapelParser::LPAREN, 0);
}

tree::TerminalNode* bapelParser::TupleTypeContext::RPAREN() {
  return getToken(bapelParser::RPAREN, 0);
}

std::vector<bapelParser::Type_Context *> bapelParser::TupleTypeContext::type_() {
  return getRuleContexts<bapelParser::Type_Context>();
}

bapelParser::Type_Context* bapelParser::TupleTypeContext::type_(size_t i) {
  return getRuleContext<bapelParser::Type_Context>(i);
}

std::vector<tree::TerminalNode *> bapelParser::TupleTypeContext::COMMA() {
  return getTokens(bapelParser::COMMA);
}

tree::TerminalNode* bapelParser::TupleTypeContext::COMMA(size_t i) {
  return getToken(bapelParser::COMMA, i);
}


size_t bapelParser::TupleTypeContext::getRuleIndex() const {
  return bapelParser::RuleTupleType;
}


antlrcpp::Any bapelParser::TupleTypeContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitTupleType(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::TupleTypeContext* bapelParser::tupleType() {
  TupleTypeContext *_localctx = _tracker.createInstance<TupleTypeContext>(_ctx, getState());
  enterRule(_localctx, 90, bapelParser::RuleTupleType);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(620);
    match(bapelParser::LPAREN);
    setState(629);
    _errHandler->sync(this);

    _la = _input->LA(1);
    if (((((_la - 14) & ~ 0x3fULL) == 0) &&
      ((1ULL << (_la - 14)) & ((1ULL << (bapelParser::FORALL - 14))
      | (1ULL << (bapelParser::STRUCT - 14))
      | (1ULL << (bapelParser::VARIANT - 14))
      | (1ULL << (bapelParser::AMP - 14))
      | (1ULL << (bapelParser::LPAREN - 14))
      | (1ULL << (bapelParser::LBRACKET - 14))
      | (1ULL << (bapelParser::SINGLE_QUOTE - 14))
      | (1ULL << (bapelParser::IDENTIFIER - 14)))) != 0)) {
      setState(621);
      type_();
      setState(626);
      _errHandler->sync(this);
      _la = _input->LA(1);
      while (_la == bapelParser::COMMA) {
        setState(622);
        match(bapelParser::COMMA);
        setState(623);
        type_();
        setState(628);
        _errHandler->sync(this);
        _la = _input->LA(1);
      }
    }
    setState(631);
    match(bapelParser::RPAREN);
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- VariantTypeContext ------------------------------------------------------------------

bapelParser::VariantTypeContext::VariantTypeContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::VariantTypeContext::VARIANT() {
  return getToken(bapelParser::VARIANT, 0);
}

tree::TerminalNode* bapelParser::VariantTypeContext::LBRACE() {
  return getToken(bapelParser::LBRACE, 0);
}

tree::TerminalNode* bapelParser::VariantTypeContext::RBRACE() {
  return getToken(bapelParser::RBRACE, 0);
}

bapelParser::TagsContext* bapelParser::VariantTypeContext::tags() {
  return getRuleContext<bapelParser::TagsContext>(0);
}

tree::TerminalNode* bapelParser::VariantTypeContext::COMMA() {
  return getToken(bapelParser::COMMA, 0);
}


size_t bapelParser::VariantTypeContext::getRuleIndex() const {
  return bapelParser::RuleVariantType;
}


antlrcpp::Any bapelParser::VariantTypeContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitVariantType(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::VariantTypeContext* bapelParser::variantType() {
  VariantTypeContext *_localctx = _tracker.createInstance<VariantTypeContext>(_ctx, getState());
  enterRule(_localctx, 92, bapelParser::RuleVariantType);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(633);
    match(bapelParser::VARIANT);
    setState(634);
    match(bapelParser::LBRACE);
    setState(639);
    _errHandler->sync(this);

    _la = _input->LA(1);
    if (_la == bapelParser::LPAREN

    || _la == bapelParser::IDENTIFIER) {
      setState(635);
      tags();

      setState(637);
      _errHandler->sync(this);

      _la = _input->LA(1);
      if (_la == bapelParser::COMMA) {
        setState(636);
        match(bapelParser::COMMA);
      }
    }
    setState(641);
    match(bapelParser::RBRACE);
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- TagsContext ------------------------------------------------------------------

bapelParser::TagsContext::TagsContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

std::vector<bapelParser::TagContext *> bapelParser::TagsContext::tag() {
  return getRuleContexts<bapelParser::TagContext>();
}

bapelParser::TagContext* bapelParser::TagsContext::tag(size_t i) {
  return getRuleContext<bapelParser::TagContext>(i);
}

std::vector<tree::TerminalNode *> bapelParser::TagsContext::COMMA() {
  return getTokens(bapelParser::COMMA);
}

tree::TerminalNode* bapelParser::TagsContext::COMMA(size_t i) {
  return getToken(bapelParser::COMMA, i);
}


size_t bapelParser::TagsContext::getRuleIndex() const {
  return bapelParser::RuleTags;
}


antlrcpp::Any bapelParser::TagsContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitTags(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::TagsContext* bapelParser::tags() {
  TagsContext *_localctx = _tracker.createInstance<TagsContext>(_ctx, getState());
  enterRule(_localctx, 94, bapelParser::RuleTags);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    size_t alt;
    enterOuterAlt(_localctx, 1);
    setState(643);
    tag();
    setState(648);
    _errHandler->sync(this);
    alt = getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 65, _ctx);
    while (alt != 2 && alt != atn::ATN::INVALID_ALT_NUMBER) {
      if (alt == 1) {
        setState(644);
        match(bapelParser::COMMA);
        setState(645);
        tag(); 
      }
      setState(650);
      _errHandler->sync(this);
      alt = getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 65, _ctx);
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- TagContext ------------------------------------------------------------------

bapelParser::TagContext::TagContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

bapelParser::IdContext* bapelParser::TagContext::id() {
  return getRuleContext<bapelParser::IdContext>(0);
}

bapelParser::Type_Context* bapelParser::TagContext::type_() {
  return getRuleContext<bapelParser::Type_Context>(0);
}


size_t bapelParser::TagContext::getRuleIndex() const {
  return bapelParser::RuleTag;
}


antlrcpp::Any bapelParser::TagContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitTag(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::TagContext* bapelParser::tag() {
  TagContext *_localctx = _tracker.createInstance<TagContext>(_ctx, getState());
  enterRule(_localctx, 96, bapelParser::RuleTag);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(651);
    id();
    setState(653);
    _errHandler->sync(this);

    _la = _input->LA(1);
    if (((((_la - 14) & ~ 0x3fULL) == 0) &&
      ((1ULL << (_la - 14)) & ((1ULL << (bapelParser::FORALL - 14))
      | (1ULL << (bapelParser::STRUCT - 14))
      | (1ULL << (bapelParser::VARIANT - 14))
      | (1ULL << (bapelParser::AMP - 14))
      | (1ULL << (bapelParser::LPAREN - 14))
      | (1ULL << (bapelParser::LBRACKET - 14))
      | (1ULL << (bapelParser::SINGLE_QUOTE - 14))
      | (1ULL << (bapelParser::IDENTIFIER - 14)))) != 0)) {
      setState(652);
      type_();
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- ExpressionContext ------------------------------------------------------------------

bapelParser::ExpressionContext::ExpressionContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

bapelParser::ExpressionWithoutBlockContext* bapelParser::ExpressionContext::expressionWithoutBlock() {
  return getRuleContext<bapelParser::ExpressionWithoutBlockContext>(0);
}

bapelParser::ExpressionWithBlockContext* bapelParser::ExpressionContext::expressionWithBlock() {
  return getRuleContext<bapelParser::ExpressionWithBlockContext>(0);
}


size_t bapelParser::ExpressionContext::getRuleIndex() const {
  return bapelParser::RuleExpression;
}


antlrcpp::Any bapelParser::ExpressionContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitExpression(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::ExpressionContext* bapelParser::expression() {
  ExpressionContext *_localctx = _tracker.createInstance<ExpressionContext>(_ctx, getState());
  enterRule(_localctx, 98, bapelParser::RuleExpression);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    setState(657);
    _errHandler->sync(this);
    switch (_input->LA(1)) {
      case bapelParser::STRUCT:
      case bapelParser::VARIANT:
      case bapelParser::RETURN:
      case bapelParser::BREAK:
      case bapelParser::CONTINUE:
      case bapelParser::MINUS:
      case bapelParser::MUL:
      case bapelParser::NOT:
      case bapelParser::AMP:
      case bapelParser::LPAREN:
      case bapelParser::IDENTIFIER:
      case bapelParser::INT_LITERAL:
      case bapelParser::FLOAT_LITERAL:
      case bapelParser::RUNE_LITERAL:
      case bapelParser::STRING_LITERAL: {
        enterOuterAlt(_localctx, 1);
        setState(655);
        expressionWithoutBlock();
        break;
      }

      case bapelParser::FN:
      case bapelParser::MATCH:
      case bapelParser::REGION:
      case bapelParser::SYNC:
      case bapelParser::IF:
      case bapelParser::FOR:
      case bapelParser::LBRACE: {
        enterOuterAlt(_localctx, 2);
        setState(656);
        expressionWithBlock();
        break;
      }

    default:
      throw NoViableAltException(this);
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- ExpressionWithoutBlockContext ------------------------------------------------------------------

bapelParser::ExpressionWithoutBlockContext::ExpressionWithoutBlockContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

bapelParser::AssignTermContext* bapelParser::ExpressionWithoutBlockContext::assignTerm() {
  return getRuleContext<bapelParser::AssignTermContext>(0);
}

bapelParser::OperatorExprContext* bapelParser::ExpressionWithoutBlockContext::operatorExpr() {
  return getRuleContext<bapelParser::OperatorExprContext>(0);
}

bapelParser::ReturnTermContext* bapelParser::ExpressionWithoutBlockContext::returnTerm() {
  return getRuleContext<bapelParser::ReturnTermContext>(0);
}

bapelParser::BreakTermContext* bapelParser::ExpressionWithoutBlockContext::breakTerm() {
  return getRuleContext<bapelParser::BreakTermContext>(0);
}

bapelParser::ContinueTermContext* bapelParser::ExpressionWithoutBlockContext::continueTerm() {
  return getRuleContext<bapelParser::ContinueTermContext>(0);
}


size_t bapelParser::ExpressionWithoutBlockContext::getRuleIndex() const {
  return bapelParser::RuleExpressionWithoutBlock;
}


antlrcpp::Any bapelParser::ExpressionWithoutBlockContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitExpressionWithoutBlock(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::ExpressionWithoutBlockContext* bapelParser::expressionWithoutBlock() {
  ExpressionWithoutBlockContext *_localctx = _tracker.createInstance<ExpressionWithoutBlockContext>(_ctx, getState());
  enterRule(_localctx, 100, bapelParser::RuleExpressionWithoutBlock);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    setState(664);
    _errHandler->sync(this);
    switch (getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 68, _ctx)) {
    case 1: {
      enterOuterAlt(_localctx, 1);
      setState(659);
      assignTerm();
      break;
    }

    case 2: {
      enterOuterAlt(_localctx, 2);
      setState(660);
      operatorExpr(0);
      break;
    }

    case 3: {
      enterOuterAlt(_localctx, 3);
      setState(661);
      returnTerm();
      break;
    }

    case 4: {
      enterOuterAlt(_localctx, 4);
      setState(662);
      breakTerm();
      break;
    }

    case 5: {
      enterOuterAlt(_localctx, 5);
      setState(663);
      continueTerm();
      break;
    }

    default:
      break;
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- ExpressionWithBlockContext ------------------------------------------------------------------

bapelParser::ExpressionWithBlockContext::ExpressionWithBlockContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

bapelParser::BlockExprContext* bapelParser::ExpressionWithBlockContext::blockExpr() {
  return getRuleContext<bapelParser::BlockExprContext>(0);
}

bapelParser::IfTermContext* bapelParser::ExpressionWithBlockContext::ifTerm() {
  return getRuleContext<bapelParser::IfTermContext>(0);
}

bapelParser::ForTermContext* bapelParser::ExpressionWithBlockContext::forTerm() {
  return getRuleContext<bapelParser::ForTermContext>(0);
}

bapelParser::LambdaTermContext* bapelParser::ExpressionWithBlockContext::lambdaTerm() {
  return getRuleContext<bapelParser::LambdaTermContext>(0);
}

bapelParser::MatchTermContext* bapelParser::ExpressionWithBlockContext::matchTerm() {
  return getRuleContext<bapelParser::MatchTermContext>(0);
}

bapelParser::RegionTermContext* bapelParser::ExpressionWithBlockContext::regionTerm() {
  return getRuleContext<bapelParser::RegionTermContext>(0);
}


size_t bapelParser::ExpressionWithBlockContext::getRuleIndex() const {
  return bapelParser::RuleExpressionWithBlock;
}


antlrcpp::Any bapelParser::ExpressionWithBlockContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitExpressionWithBlock(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::ExpressionWithBlockContext* bapelParser::expressionWithBlock() {
  ExpressionWithBlockContext *_localctx = _tracker.createInstance<ExpressionWithBlockContext>(_ctx, getState());
  enterRule(_localctx, 102, bapelParser::RuleExpressionWithBlock);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    setState(672);
    _errHandler->sync(this);
    switch (_input->LA(1)) {
      case bapelParser::LBRACE: {
        enterOuterAlt(_localctx, 1);
        setState(666);
        blockExpr();
        break;
      }

      case bapelParser::IF: {
        enterOuterAlt(_localctx, 2);
        setState(667);
        ifTerm();
        break;
      }

      case bapelParser::FOR: {
        enterOuterAlt(_localctx, 3);
        setState(668);
        forTerm();
        break;
      }

      case bapelParser::FN: {
        enterOuterAlt(_localctx, 4);
        setState(669);
        lambdaTerm();
        break;
      }

      case bapelParser::MATCH: {
        enterOuterAlt(_localctx, 5);
        setState(670);
        matchTerm();
        break;
      }

      case bapelParser::REGION:
      case bapelParser::SYNC: {
        enterOuterAlt(_localctx, 6);
        setState(671);
        regionTerm();
        break;
      }

    default:
      throw NoViableAltException(this);
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- AssignLhsContext ------------------------------------------------------------------

bapelParser::AssignLhsContext::AssignLhsContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

bapelParser::IdContext* bapelParser::AssignLhsContext::id() {
  return getRuleContext<bapelParser::IdContext>(0);
}

std::vector<tree::TerminalNode *> bapelParser::AssignLhsContext::DOT() {
  return getTokens(bapelParser::DOT);
}

tree::TerminalNode* bapelParser::AssignLhsContext::DOT(size_t i) {
  return getToken(bapelParser::DOT, i);
}

std::vector<tree::TerminalNode *> bapelParser::AssignLhsContext::IDENTIFIER() {
  return getTokens(bapelParser::IDENTIFIER);
}

tree::TerminalNode* bapelParser::AssignLhsContext::IDENTIFIER(size_t i) {
  return getToken(bapelParser::IDENTIFIER, i);
}

std::vector<tree::TerminalNode *> bapelParser::AssignLhsContext::INT_LITERAL() {
  return getTokens(bapelParser::INT_LITERAL);
}

tree::TerminalNode* bapelParser::AssignLhsContext::INT_LITERAL(size_t i) {
  return getToken(bapelParser::INT_LITERAL, i);
}

tree::TerminalNode* bapelParser::AssignLhsContext::MUL() {
  return getToken(bapelParser::MUL, 0);
}

bapelParser::PrimaryExprContext* bapelParser::AssignLhsContext::primaryExpr() {
  return getRuleContext<bapelParser::PrimaryExprContext>(0);
}

tree::TerminalNode* bapelParser::AssignLhsContext::LPAREN() {
  return getToken(bapelParser::LPAREN, 0);
}

tree::TerminalNode* bapelParser::AssignLhsContext::RPAREN() {
  return getToken(bapelParser::RPAREN, 0);
}

bapelParser::TupleExprContext* bapelParser::AssignLhsContext::tupleExpr() {
  return getRuleContext<bapelParser::TupleExprContext>(0);
}


size_t bapelParser::AssignLhsContext::getRuleIndex() const {
  return bapelParser::RuleAssignLhs;
}


antlrcpp::Any bapelParser::AssignLhsContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitAssignLhs(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::AssignLhsContext* bapelParser::assignLhs() {
  AssignLhsContext *_localctx = _tracker.createInstance<AssignLhsContext>(_ctx, getState());
  enterRule(_localctx, 104, bapelParser::RuleAssignLhs);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    setState(696);
    _errHandler->sync(this);
    switch (getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 72, _ctx)) {
    case 1: {
      enterOuterAlt(_localctx, 1);
      setState(674);
      id();
      setState(679);
      _errHandler->sync(this);
      _la = _input->LA(1);
      while (_la == bapelParser::DOT) {
        setState(675);
        match(bapelParser::DOT);
        setState(676);
        _la = _input->LA(1);
        if (!(_la == bapelParser::IDENTIFIER

        || _la == bapelParser::INT_LITERAL)) {
        _errHandler->recoverInline(this);
        }
        else {
          _errHandler->reportMatch(this);
          consume();
        }
        setState(681);
        _errHandler->sync(this);
        _la = _input->LA(1);
      }
      break;
    }

    case 2: {
      enterOuterAlt(_localctx, 2);
      setState(682);
      match(bapelParser::MUL);
      setState(683);
      primaryExpr();
      break;
    }

    case 3: {
      enterOuterAlt(_localctx, 3);
      setState(684);
      match(bapelParser::LPAREN);
      setState(685);
      match(bapelParser::MUL);
      setState(686);
      primaryExpr();
      setState(687);
      match(bapelParser::RPAREN);
      setState(692);
      _errHandler->sync(this);
      _la = _input->LA(1);
      while (_la == bapelParser::DOT) {
        setState(688);
        match(bapelParser::DOT);
        setState(689);
        _la = _input->LA(1);
        if (!(_la == bapelParser::IDENTIFIER

        || _la == bapelParser::INT_LITERAL)) {
        _errHandler->recoverInline(this);
        }
        else {
          _errHandler->reportMatch(this);
          consume();
        }
        setState(694);
        _errHandler->sync(this);
        _la = _input->LA(1);
      }
      break;
    }

    case 4: {
      enterOuterAlt(_localctx, 4);
      setState(695);
      tupleExpr();
      break;
    }

    default:
      break;
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- AssignTermContext ------------------------------------------------------------------

bapelParser::AssignTermContext::AssignTermContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

bapelParser::AssignLhsContext* bapelParser::AssignTermContext::assignLhs() {
  return getRuleContext<bapelParser::AssignLhsContext>(0);
}

tree::TerminalNode* bapelParser::AssignTermContext::LARROW() {
  return getToken(bapelParser::LARROW, 0);
}

bapelParser::ExpressionContext* bapelParser::AssignTermContext::expression() {
  return getRuleContext<bapelParser::ExpressionContext>(0);
}


size_t bapelParser::AssignTermContext::getRuleIndex() const {
  return bapelParser::RuleAssignTerm;
}


antlrcpp::Any bapelParser::AssignTermContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitAssignTerm(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::AssignTermContext* bapelParser::assignTerm() {
  AssignTermContext *_localctx = _tracker.createInstance<AssignTermContext>(_ctx, getState());
  enterRule(_localctx, 106, bapelParser::RuleAssignTerm);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(698);
    assignLhs();
    setState(699);
    match(bapelParser::LARROW);
    setState(700);
    expression();
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- ReturnTermContext ------------------------------------------------------------------

bapelParser::ReturnTermContext::ReturnTermContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::ReturnTermContext::RETURN() {
  return getToken(bapelParser::RETURN, 0);
}

bapelParser::ExpressionWithoutBlockContext* bapelParser::ReturnTermContext::expressionWithoutBlock() {
  return getRuleContext<bapelParser::ExpressionWithoutBlockContext>(0);
}


size_t bapelParser::ReturnTermContext::getRuleIndex() const {
  return bapelParser::RuleReturnTerm;
}


antlrcpp::Any bapelParser::ReturnTermContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitReturnTerm(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::ReturnTermContext* bapelParser::returnTerm() {
  ReturnTermContext *_localctx = _tracker.createInstance<ReturnTermContext>(_ctx, getState());
  enterRule(_localctx, 108, bapelParser::RuleReturnTerm);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(702);
    match(bapelParser::RETURN);
    setState(703);
    expressionWithoutBlock();
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- BreakTermContext ------------------------------------------------------------------

bapelParser::BreakTermContext::BreakTermContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::BreakTermContext::BREAK() {
  return getToken(bapelParser::BREAK, 0);
}


size_t bapelParser::BreakTermContext::getRuleIndex() const {
  return bapelParser::RuleBreakTerm;
}


antlrcpp::Any bapelParser::BreakTermContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitBreakTerm(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::BreakTermContext* bapelParser::breakTerm() {
  BreakTermContext *_localctx = _tracker.createInstance<BreakTermContext>(_ctx, getState());
  enterRule(_localctx, 110, bapelParser::RuleBreakTerm);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(705);
    match(bapelParser::BREAK);
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- ContinueTermContext ------------------------------------------------------------------

bapelParser::ContinueTermContext::ContinueTermContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::ContinueTermContext::CONTINUE() {
  return getToken(bapelParser::CONTINUE, 0);
}


size_t bapelParser::ContinueTermContext::getRuleIndex() const {
  return bapelParser::RuleContinueTerm;
}


antlrcpp::Any bapelParser::ContinueTermContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitContinueTerm(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::ContinueTermContext* bapelParser::continueTerm() {
  ContinueTermContext *_localctx = _tracker.createInstance<ContinueTermContext>(_ctx, getState());
  enterRule(_localctx, 112, bapelParser::RuleContinueTerm);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(707);
    match(bapelParser::CONTINUE);
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- IfTermContext ------------------------------------------------------------------

bapelParser::IfTermContext::IfTermContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::IfTermContext::IF() {
  return getToken(bapelParser::IF, 0);
}

bapelParser::ExpressionWithoutBlockContext* bapelParser::IfTermContext::expressionWithoutBlock() {
  return getRuleContext<bapelParser::ExpressionWithoutBlockContext>(0);
}

std::vector<bapelParser::BlockExprContext *> bapelParser::IfTermContext::blockExpr() {
  return getRuleContexts<bapelParser::BlockExprContext>();
}

bapelParser::BlockExprContext* bapelParser::IfTermContext::blockExpr(size_t i) {
  return getRuleContext<bapelParser::BlockExprContext>(i);
}

tree::TerminalNode* bapelParser::IfTermContext::ELSE() {
  return getToken(bapelParser::ELSE, 0);
}

bapelParser::IfTermContext* bapelParser::IfTermContext::ifTerm() {
  return getRuleContext<bapelParser::IfTermContext>(0);
}


size_t bapelParser::IfTermContext::getRuleIndex() const {
  return bapelParser::RuleIfTerm;
}


antlrcpp::Any bapelParser::IfTermContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitIfTerm(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::IfTermContext* bapelParser::ifTerm() {
  IfTermContext *_localctx = _tracker.createInstance<IfTermContext>(_ctx, getState());
  enterRule(_localctx, 114, bapelParser::RuleIfTerm);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(709);
    match(bapelParser::IF);
    setState(710);
    expressionWithoutBlock();
    setState(711);
    blockExpr();
    setState(717);
    _errHandler->sync(this);

    _la = _input->LA(1);
    if (_la == bapelParser::ELSE) {
      setState(712);
      match(bapelParser::ELSE);
      setState(715);
      _errHandler->sync(this);
      switch (_input->LA(1)) {
        case bapelParser::LBRACE: {
          setState(713);
          blockExpr();
          break;
        }

        case bapelParser::IF: {
          setState(714);
          ifTerm();
          break;
        }

      default:
        throw NoViableAltException(this);
      }
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- ForTermContext ------------------------------------------------------------------

bapelParser::ForTermContext::ForTermContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}


size_t bapelParser::ForTermContext::getRuleIndex() const {
  return bapelParser::RuleForTerm;
}

void bapelParser::ForTermContext::copyFrom(ForTermContext *ctx) {
  ParserRuleContext::copyFrom(ctx);
}

//----------------- ForCondTermContext ------------------------------------------------------------------

tree::TerminalNode* bapelParser::ForCondTermContext::FOR() {
  return getToken(bapelParser::FOR, 0);
}

bapelParser::BlockExprContext* bapelParser::ForCondTermContext::blockExpr() {
  return getRuleContext<bapelParser::BlockExprContext>(0);
}

bapelParser::ExpressionWithoutBlockContext* bapelParser::ForCondTermContext::expressionWithoutBlock() {
  return getRuleContext<bapelParser::ExpressionWithoutBlockContext>(0);
}

bapelParser::ForCondTermContext::ForCondTermContext(ForTermContext *ctx) { copyFrom(ctx); }


antlrcpp::Any bapelParser::ForCondTermContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitForCondTerm(this);
  else
    return visitor->visitChildren(this);
}
//----------------- ForInTermContext ------------------------------------------------------------------

tree::TerminalNode* bapelParser::ForInTermContext::FOR() {
  return getToken(bapelParser::FOR, 0);
}

bapelParser::PatternContext* bapelParser::ForInTermContext::pattern() {
  return getRuleContext<bapelParser::PatternContext>(0);
}

tree::TerminalNode* bapelParser::ForInTermContext::IN() {
  return getToken(bapelParser::IN, 0);
}

bapelParser::ExpressionWithoutBlockContext* bapelParser::ForInTermContext::expressionWithoutBlock() {
  return getRuleContext<bapelParser::ExpressionWithoutBlockContext>(0);
}

bapelParser::BlockExprContext* bapelParser::ForInTermContext::blockExpr() {
  return getRuleContext<bapelParser::BlockExprContext>(0);
}

bapelParser::ForInTermContext::ForInTermContext(ForTermContext *ctx) { copyFrom(ctx); }


antlrcpp::Any bapelParser::ForInTermContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitForInTerm(this);
  else
    return visitor->visitChildren(this);
}
bapelParser::ForTermContext* bapelParser::forTerm() {
  ForTermContext *_localctx = _tracker.createInstance<ForTermContext>(_ctx, getState());
  enterRule(_localctx, 116, bapelParser::RuleForTerm);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    setState(730);
    _errHandler->sync(this);
    switch (getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 76, _ctx)) {
    case 1: {
      _localctx = dynamic_cast<ForTermContext *>(_tracker.createInstance<bapelParser::ForInTermContext>(_localctx));
      enterOuterAlt(_localctx, 1);
      setState(719);
      match(bapelParser::FOR);
      setState(720);
      pattern();
      setState(721);
      match(bapelParser::IN);
      setState(722);
      expressionWithoutBlock();
      setState(723);
      blockExpr();
      break;
    }

    case 2: {
      _localctx = dynamic_cast<ForTermContext *>(_tracker.createInstance<bapelParser::ForCondTermContext>(_localctx));
      enterOuterAlt(_localctx, 2);
      setState(725);
      match(bapelParser::FOR);
      setState(727);
      _errHandler->sync(this);

      _la = _input->LA(1);
      if (((((_la - 15) & ~ 0x3fULL) == 0) &&
        ((1ULL << (_la - 15)) & ((1ULL << (bapelParser::STRUCT - 15))
        | (1ULL << (bapelParser::VARIANT - 15))
        | (1ULL << (bapelParser::RETURN - 15))
        | (1ULL << (bapelParser::BREAK - 15))
        | (1ULL << (bapelParser::CONTINUE - 15))
        | (1ULL << (bapelParser::MINUS - 15))
        | (1ULL << (bapelParser::MUL - 15))
        | (1ULL << (bapelParser::NOT - 15))
        | (1ULL << (bapelParser::AMP - 15))
        | (1ULL << (bapelParser::LPAREN - 15))
        | (1ULL << (bapelParser::IDENTIFIER - 15))
        | (1ULL << (bapelParser::INT_LITERAL - 15))
        | (1ULL << (bapelParser::FLOAT_LITERAL - 15))
        | (1ULL << (bapelParser::RUNE_LITERAL - 15))
        | (1ULL << (bapelParser::STRING_LITERAL - 15)))) != 0)) {
        setState(726);
        expressionWithoutBlock();
      }
      setState(729);
      blockExpr();
      break;
    }

    default:
      break;
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- CaptureListContext ------------------------------------------------------------------

bapelParser::CaptureListContext::CaptureListContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::CaptureListContext::LBRACKET() {
  return getToken(bapelParser::LBRACKET, 0);
}

std::vector<bapelParser::CaptureItemContext *> bapelParser::CaptureListContext::captureItem() {
  return getRuleContexts<bapelParser::CaptureItemContext>();
}

bapelParser::CaptureItemContext* bapelParser::CaptureListContext::captureItem(size_t i) {
  return getRuleContext<bapelParser::CaptureItemContext>(i);
}

tree::TerminalNode* bapelParser::CaptureListContext::RBRACKET() {
  return getToken(bapelParser::RBRACKET, 0);
}

std::vector<tree::TerminalNode *> bapelParser::CaptureListContext::COMMA() {
  return getTokens(bapelParser::COMMA);
}

tree::TerminalNode* bapelParser::CaptureListContext::COMMA(size_t i) {
  return getToken(bapelParser::COMMA, i);
}


size_t bapelParser::CaptureListContext::getRuleIndex() const {
  return bapelParser::RuleCaptureList;
}


antlrcpp::Any bapelParser::CaptureListContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitCaptureList(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::CaptureListContext* bapelParser::captureList() {
  CaptureListContext *_localctx = _tracker.createInstance<CaptureListContext>(_ctx, getState());
  enterRule(_localctx, 118, bapelParser::RuleCaptureList);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(732);
    match(bapelParser::LBRACKET);
    setState(733);
    captureItem();
    setState(738);
    _errHandler->sync(this);
    _la = _input->LA(1);
    while (_la == bapelParser::COMMA) {
      setState(734);
      match(bapelParser::COMMA);
      setState(735);
      captureItem();
      setState(740);
      _errHandler->sync(this);
      _la = _input->LA(1);
    }
    setState(741);
    match(bapelParser::RBRACKET);
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- CaptureItemContext ------------------------------------------------------------------

bapelParser::CaptureItemContext::CaptureItemContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::CaptureItemContext::IDENTIFIER() {
  return getToken(bapelParser::IDENTIFIER, 0);
}

tree::TerminalNode* bapelParser::CaptureItemContext::AMP() {
  return getToken(bapelParser::AMP, 0);
}


size_t bapelParser::CaptureItemContext::getRuleIndex() const {
  return bapelParser::RuleCaptureItem;
}


antlrcpp::Any bapelParser::CaptureItemContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitCaptureItem(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::CaptureItemContext* bapelParser::captureItem() {
  CaptureItemContext *_localctx = _tracker.createInstance<CaptureItemContext>(_ctx, getState());
  enterRule(_localctx, 120, bapelParser::RuleCaptureItem);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(744);
    _errHandler->sync(this);

    _la = _input->LA(1);
    if (_la == bapelParser::AMP) {
      setState(743);
      match(bapelParser::AMP);
    }
    setState(746);
    match(bapelParser::IDENTIFIER);
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- LambdaArgContext ------------------------------------------------------------------

bapelParser::LambdaArgContext::LambdaArgContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::LambdaArgContext::IDENTIFIER() {
  return getToken(bapelParser::IDENTIFIER, 0);
}

tree::TerminalNode* bapelParser::LambdaArgContext::COLON() {
  return getToken(bapelParser::COLON, 0);
}

bapelParser::Type_Context* bapelParser::LambdaArgContext::type_() {
  return getRuleContext<bapelParser::Type_Context>(0);
}


size_t bapelParser::LambdaArgContext::getRuleIndex() const {
  return bapelParser::RuleLambdaArg;
}


antlrcpp::Any bapelParser::LambdaArgContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitLambdaArg(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::LambdaArgContext* bapelParser::lambdaArg() {
  LambdaArgContext *_localctx = _tracker.createInstance<LambdaArgContext>(_ctx, getState());
  enterRule(_localctx, 122, bapelParser::RuleLambdaArg);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(748);
    match(bapelParser::IDENTIFIER);
    setState(751);
    _errHandler->sync(this);

    _la = _input->LA(1);
    if (_la == bapelParser::COLON) {
      setState(749);
      match(bapelParser::COLON);
      setState(750);
      type_();
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- LambdaArgsContext ------------------------------------------------------------------

bapelParser::LambdaArgsContext::LambdaArgsContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::LambdaArgsContext::LPAREN() {
  return getToken(bapelParser::LPAREN, 0);
}

tree::TerminalNode* bapelParser::LambdaArgsContext::RPAREN() {
  return getToken(bapelParser::RPAREN, 0);
}

std::vector<bapelParser::LambdaArgContext *> bapelParser::LambdaArgsContext::lambdaArg() {
  return getRuleContexts<bapelParser::LambdaArgContext>();
}

bapelParser::LambdaArgContext* bapelParser::LambdaArgsContext::lambdaArg(size_t i) {
  return getRuleContext<bapelParser::LambdaArgContext>(i);
}

std::vector<tree::TerminalNode *> bapelParser::LambdaArgsContext::COMMA() {
  return getTokens(bapelParser::COMMA);
}

tree::TerminalNode* bapelParser::LambdaArgsContext::COMMA(size_t i) {
  return getToken(bapelParser::COMMA, i);
}


size_t bapelParser::LambdaArgsContext::getRuleIndex() const {
  return bapelParser::RuleLambdaArgs;
}


antlrcpp::Any bapelParser::LambdaArgsContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitLambdaArgs(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::LambdaArgsContext* bapelParser::lambdaArgs() {
  LambdaArgsContext *_localctx = _tracker.createInstance<LambdaArgsContext>(_ctx, getState());
  enterRule(_localctx, 124, bapelParser::RuleLambdaArgs);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(753);
    match(bapelParser::LPAREN);
    setState(762);
    _errHandler->sync(this);

    _la = _input->LA(1);
    if (_la == bapelParser::IDENTIFIER) {
      setState(754);
      lambdaArg();
      setState(759);
      _errHandler->sync(this);
      _la = _input->LA(1);
      while (_la == bapelParser::COMMA) {
        setState(755);
        match(bapelParser::COMMA);
        setState(756);
        lambdaArg();
        setState(761);
        _errHandler->sync(this);
        _la = _input->LA(1);
      }
    }
    setState(764);
    match(bapelParser::RPAREN);
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- LambdaTermContext ------------------------------------------------------------------

bapelParser::LambdaTermContext::LambdaTermContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::LambdaTermContext::FN() {
  return getToken(bapelParser::FN, 0);
}

bapelParser::LambdaArgsContext* bapelParser::LambdaTermContext::lambdaArgs() {
  return getRuleContext<bapelParser::LambdaArgsContext>(0);
}

bapelParser::BlockExprContext* bapelParser::LambdaTermContext::blockExpr() {
  return getRuleContext<bapelParser::BlockExprContext>(0);
}

bapelParser::TypeAbstractionContext* bapelParser::LambdaTermContext::typeAbstraction() {
  return getRuleContext<bapelParser::TypeAbstractionContext>(0);
}

bapelParser::CaptureListContext* bapelParser::LambdaTermContext::captureList() {
  return getRuleContext<bapelParser::CaptureListContext>(0);
}


size_t bapelParser::LambdaTermContext::getRuleIndex() const {
  return bapelParser::RuleLambdaTerm;
}


antlrcpp::Any bapelParser::LambdaTermContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitLambdaTerm(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::LambdaTermContext* bapelParser::lambdaTerm() {
  LambdaTermContext *_localctx = _tracker.createInstance<LambdaTermContext>(_ctx, getState());
  enterRule(_localctx, 126, bapelParser::RuleLambdaTerm);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(766);
    match(bapelParser::FN);
    setState(768);
    _errHandler->sync(this);

    switch (getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 82, _ctx)) {
    case 1: {
      setState(767);
      typeAbstraction();
      break;
    }

    default:
      break;
    }
    setState(771);
    _errHandler->sync(this);

    _la = _input->LA(1);
    if (_la == bapelParser::LBRACKET) {
      setState(770);
      captureList();
    }
    setState(773);
    lambdaArgs();
    setState(774);
    blockExpr();
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- MatchTermContext ------------------------------------------------------------------

bapelParser::MatchTermContext::MatchTermContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}


size_t bapelParser::MatchTermContext::getRuleIndex() const {
  return bapelParser::RuleMatchTerm;
}

void bapelParser::MatchTermContext::copyFrom(MatchTermContext *ctx) {
  ParserRuleContext::copyFrom(ctx);
}

//----------------- MatchCondTermContext ------------------------------------------------------------------

tree::TerminalNode* bapelParser::MatchCondTermContext::MATCH() {
  return getToken(bapelParser::MATCH, 0);
}

tree::TerminalNode* bapelParser::MatchCondTermContext::LBRACE() {
  return getToken(bapelParser::LBRACE, 0);
}

bapelParser::CondMatchArmsContext* bapelParser::MatchCondTermContext::condMatchArms() {
  return getRuleContext<bapelParser::CondMatchArmsContext>(0);
}

tree::TerminalNode* bapelParser::MatchCondTermContext::RBRACE() {
  return getToken(bapelParser::RBRACE, 0);
}

tree::TerminalNode* bapelParser::MatchCondTermContext::COMMA() {
  return getToken(bapelParser::COMMA, 0);
}

bapelParser::MatchCondTermContext::MatchCondTermContext(MatchTermContext *ctx) { copyFrom(ctx); }


antlrcpp::Any bapelParser::MatchCondTermContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitMatchCondTerm(this);
  else
    return visitor->visitChildren(this);
}
//----------------- MatchExprTermContext ------------------------------------------------------------------

tree::TerminalNode* bapelParser::MatchExprTermContext::MATCH() {
  return getToken(bapelParser::MATCH, 0);
}

bapelParser::ExpressionContext* bapelParser::MatchExprTermContext::expression() {
  return getRuleContext<bapelParser::ExpressionContext>(0);
}

tree::TerminalNode* bapelParser::MatchExprTermContext::LBRACE() {
  return getToken(bapelParser::LBRACE, 0);
}

bapelParser::MatchArmsContext* bapelParser::MatchExprTermContext::matchArms() {
  return getRuleContext<bapelParser::MatchArmsContext>(0);
}

tree::TerminalNode* bapelParser::MatchExprTermContext::RBRACE() {
  return getToken(bapelParser::RBRACE, 0);
}

tree::TerminalNode* bapelParser::MatchExprTermContext::COMMA() {
  return getToken(bapelParser::COMMA, 0);
}

bapelParser::MatchExprTermContext::MatchExprTermContext(MatchTermContext *ctx) { copyFrom(ctx); }


antlrcpp::Any bapelParser::MatchExprTermContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitMatchExprTerm(this);
  else
    return visitor->visitChildren(this);
}
bapelParser::MatchTermContext* bapelParser::matchTerm() {
  MatchTermContext *_localctx = _tracker.createInstance<MatchTermContext>(_ctx, getState());
  enterRule(_localctx, 128, bapelParser::RuleMatchTerm);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    setState(793);
    _errHandler->sync(this);
    switch (getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 86, _ctx)) {
    case 1: {
      _localctx = dynamic_cast<MatchTermContext *>(_tracker.createInstance<bapelParser::MatchExprTermContext>(_localctx));
      enterOuterAlt(_localctx, 1);
      setState(776);
      match(bapelParser::MATCH);
      setState(777);
      expression();
      setState(778);
      match(bapelParser::LBRACE);
      setState(779);
      matchArms();

      setState(781);
      _errHandler->sync(this);

      _la = _input->LA(1);
      if (_la == bapelParser::COMMA) {
        setState(780);
        match(bapelParser::COMMA);
      }
      setState(783);
      match(bapelParser::RBRACE);
      break;
    }

    case 2: {
      _localctx = dynamic_cast<MatchTermContext *>(_tracker.createInstance<bapelParser::MatchCondTermContext>(_localctx));
      enterOuterAlt(_localctx, 2);
      setState(785);
      match(bapelParser::MATCH);
      setState(786);
      match(bapelParser::LBRACE);
      setState(787);
      condMatchArms();

      setState(789);
      _errHandler->sync(this);

      _la = _input->LA(1);
      if (_la == bapelParser::COMMA) {
        setState(788);
        match(bapelParser::COMMA);
      }
      setState(791);
      match(bapelParser::RBRACE);
      break;
    }

    default:
      break;
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- MatchArmsContext ------------------------------------------------------------------

bapelParser::MatchArmsContext::MatchArmsContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

std::vector<bapelParser::MatchArmContext *> bapelParser::MatchArmsContext::matchArm() {
  return getRuleContexts<bapelParser::MatchArmContext>();
}

bapelParser::MatchArmContext* bapelParser::MatchArmsContext::matchArm(size_t i) {
  return getRuleContext<bapelParser::MatchArmContext>(i);
}

std::vector<tree::TerminalNode *> bapelParser::MatchArmsContext::COMMA() {
  return getTokens(bapelParser::COMMA);
}

tree::TerminalNode* bapelParser::MatchArmsContext::COMMA(size_t i) {
  return getToken(bapelParser::COMMA, i);
}


size_t bapelParser::MatchArmsContext::getRuleIndex() const {
  return bapelParser::RuleMatchArms;
}


antlrcpp::Any bapelParser::MatchArmsContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitMatchArms(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::MatchArmsContext* bapelParser::matchArms() {
  MatchArmsContext *_localctx = _tracker.createInstance<MatchArmsContext>(_ctx, getState());
  enterRule(_localctx, 130, bapelParser::RuleMatchArms);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    size_t alt;
    enterOuterAlt(_localctx, 1);
    setState(795);
    matchArm();
    setState(800);
    _errHandler->sync(this);
    alt = getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 87, _ctx);
    while (alt != 2 && alt != atn::ATN::INVALID_ALT_NUMBER) {
      if (alt == 1) {
        setState(796);
        match(bapelParser::COMMA);
        setState(797);
        matchArm(); 
      }
      setState(802);
      _errHandler->sync(this);
      alt = getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 87, _ctx);
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- MatchArmContext ------------------------------------------------------------------

bapelParser::MatchArmContext::MatchArmContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

bapelParser::IdContext* bapelParser::MatchArmContext::id() {
  return getRuleContext<bapelParser::IdContext>(0);
}

tree::TerminalNode* bapelParser::MatchArmContext::FAT_ARROW() {
  return getToken(bapelParser::FAT_ARROW, 0);
}

bapelParser::ExpressionContext* bapelParser::MatchArmContext::expression() {
  return getRuleContext<bapelParser::ExpressionContext>(0);
}

bapelParser::PatternContext* bapelParser::MatchArmContext::pattern() {
  return getRuleContext<bapelParser::PatternContext>(0);
}


size_t bapelParser::MatchArmContext::getRuleIndex() const {
  return bapelParser::RuleMatchArm;
}


antlrcpp::Any bapelParser::MatchArmContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitMatchArm(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::MatchArmContext* bapelParser::matchArm() {
  MatchArmContext *_localctx = _tracker.createInstance<MatchArmContext>(_ctx, getState());
  enterRule(_localctx, 132, bapelParser::RuleMatchArm);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(803);
    id();
    setState(805);
    _errHandler->sync(this);

    _la = _input->LA(1);
    if (((((_la - 50) & ~ 0x3fULL) == 0) &&
      ((1ULL << (_la - 50)) & ((1ULL << (bapelParser::AMP - 50))
      | (1ULL << (bapelParser::LBRACE - 50))
      | (1ULL << (bapelParser::LPAREN - 50))
      | (1ULL << (bapelParser::IDENTIFIER - 50)))) != 0)) {
      setState(804);
      pattern();
    }
    setState(807);
    match(bapelParser::FAT_ARROW);
    setState(808);
    expression();
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- CondMatchArmsContext ------------------------------------------------------------------

bapelParser::CondMatchArmsContext::CondMatchArmsContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

std::vector<bapelParser::CondMatchArmContext *> bapelParser::CondMatchArmsContext::condMatchArm() {
  return getRuleContexts<bapelParser::CondMatchArmContext>();
}

bapelParser::CondMatchArmContext* bapelParser::CondMatchArmsContext::condMatchArm(size_t i) {
  return getRuleContext<bapelParser::CondMatchArmContext>(i);
}

std::vector<tree::TerminalNode *> bapelParser::CondMatchArmsContext::COMMA() {
  return getTokens(bapelParser::COMMA);
}

tree::TerminalNode* bapelParser::CondMatchArmsContext::COMMA(size_t i) {
  return getToken(bapelParser::COMMA, i);
}


size_t bapelParser::CondMatchArmsContext::getRuleIndex() const {
  return bapelParser::RuleCondMatchArms;
}


antlrcpp::Any bapelParser::CondMatchArmsContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitCondMatchArms(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::CondMatchArmsContext* bapelParser::condMatchArms() {
  CondMatchArmsContext *_localctx = _tracker.createInstance<CondMatchArmsContext>(_ctx, getState());
  enterRule(_localctx, 134, bapelParser::RuleCondMatchArms);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    size_t alt;
    enterOuterAlt(_localctx, 1);
    setState(810);
    condMatchArm();
    setState(815);
    _errHandler->sync(this);
    alt = getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 89, _ctx);
    while (alt != 2 && alt != atn::ATN::INVALID_ALT_NUMBER) {
      if (alt == 1) {
        setState(811);
        match(bapelParser::COMMA);
        setState(812);
        condMatchArm(); 
      }
      setState(817);
      _errHandler->sync(this);
      alt = getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 89, _ctx);
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- CondMatchArmContext ------------------------------------------------------------------

bapelParser::CondMatchArmContext::CondMatchArmContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

std::vector<bapelParser::ExpressionContext *> bapelParser::CondMatchArmContext::expression() {
  return getRuleContexts<bapelParser::ExpressionContext>();
}

bapelParser::ExpressionContext* bapelParser::CondMatchArmContext::expression(size_t i) {
  return getRuleContext<bapelParser::ExpressionContext>(i);
}

tree::TerminalNode* bapelParser::CondMatchArmContext::FAT_ARROW() {
  return getToken(bapelParser::FAT_ARROW, 0);
}


size_t bapelParser::CondMatchArmContext::getRuleIndex() const {
  return bapelParser::RuleCondMatchArm;
}


antlrcpp::Any bapelParser::CondMatchArmContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitCondMatchArm(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::CondMatchArmContext* bapelParser::condMatchArm() {
  CondMatchArmContext *_localctx = _tracker.createInstance<CondMatchArmContext>(_ctx, getState());
  enterRule(_localctx, 136, bapelParser::RuleCondMatchArm);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(818);
    expression();
    setState(819);
    match(bapelParser::FAT_ARROW);
    setState(820);
    expression();
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- PatternContext ------------------------------------------------------------------

bapelParser::PatternContext::PatternContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::PatternContext::IDENTIFIER() {
  return getToken(bapelParser::IDENTIFIER, 0);
}

tree::TerminalNode* bapelParser::PatternContext::AMP() {
  return getToken(bapelParser::AMP, 0);
}

tree::TerminalNode* bapelParser::PatternContext::LPAREN() {
  return getToken(bapelParser::LPAREN, 0);
}

std::vector<bapelParser::PatternContext *> bapelParser::PatternContext::pattern() {
  return getRuleContexts<bapelParser::PatternContext>();
}

bapelParser::PatternContext* bapelParser::PatternContext::pattern(size_t i) {
  return getRuleContext<bapelParser::PatternContext>(i);
}

tree::TerminalNode* bapelParser::PatternContext::RPAREN() {
  return getToken(bapelParser::RPAREN, 0);
}

std::vector<tree::TerminalNode *> bapelParser::PatternContext::COMMA() {
  return getTokens(bapelParser::COMMA);
}

tree::TerminalNode* bapelParser::PatternContext::COMMA(size_t i) {
  return getToken(bapelParser::COMMA, i);
}

tree::TerminalNode* bapelParser::PatternContext::LBRACE() {
  return getToken(bapelParser::LBRACE, 0);
}

std::vector<bapelParser::StructPatFieldContext *> bapelParser::PatternContext::structPatField() {
  return getRuleContexts<bapelParser::StructPatFieldContext>();
}

bapelParser::StructPatFieldContext* bapelParser::PatternContext::structPatField(size_t i) {
  return getRuleContext<bapelParser::StructPatFieldContext>(i);
}

tree::TerminalNode* bapelParser::PatternContext::RBRACE() {
  return getToken(bapelParser::RBRACE, 0);
}


size_t bapelParser::PatternContext::getRuleIndex() const {
  return bapelParser::RulePattern;
}


antlrcpp::Any bapelParser::PatternContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitPattern(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::PatternContext* bapelParser::pattern() {
  PatternContext *_localctx = _tracker.createInstance<PatternContext>(_ctx, getState());
  enterRule(_localctx, 138, bapelParser::RulePattern);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    size_t alt;
    setState(850);
    _errHandler->sync(this);
    switch (_input->LA(1)) {
      case bapelParser::AMP:
      case bapelParser::IDENTIFIER: {
        enterOuterAlt(_localctx, 1);
        setState(823);
        _errHandler->sync(this);

        _la = _input->LA(1);
        if (_la == bapelParser::AMP) {
          setState(822);
          match(bapelParser::AMP);
        }
        setState(825);
        match(bapelParser::IDENTIFIER);
        break;
      }

      case bapelParser::LPAREN: {
        enterOuterAlt(_localctx, 2);
        setState(826);
        match(bapelParser::LPAREN);
        setState(827);
        pattern();
        setState(830); 
        _errHandler->sync(this);
        _la = _input->LA(1);
        do {
          setState(828);
          match(bapelParser::COMMA);
          setState(829);
          pattern();
          setState(832); 
          _errHandler->sync(this);
          _la = _input->LA(1);
        } while (_la == bapelParser::COMMA);
        setState(834);
        match(bapelParser::RPAREN);
        break;
      }

      case bapelParser::LBRACE: {
        enterOuterAlt(_localctx, 3);
        setState(836);
        match(bapelParser::LBRACE);
        setState(837);
        structPatField();
        setState(842);
        _errHandler->sync(this);
        alt = getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 92, _ctx);
        while (alt != 2 && alt != atn::ATN::INVALID_ALT_NUMBER) {
          if (alt == 1) {
            setState(838);
            match(bapelParser::COMMA);
            setState(839);
            structPatField(); 
          }
          setState(844);
          _errHandler->sync(this);
          alt = getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 92, _ctx);
        }
        setState(846);
        _errHandler->sync(this);

        _la = _input->LA(1);
        if (_la == bapelParser::COMMA) {
          setState(845);
          match(bapelParser::COMMA);
        }
        setState(848);
        match(bapelParser::RBRACE);
        break;
      }

    default:
      throw NoViableAltException(this);
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- StructPatFieldContext ------------------------------------------------------------------

bapelParser::StructPatFieldContext::StructPatFieldContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::StructPatFieldContext::IDENTIFIER() {
  return getToken(bapelParser::IDENTIFIER, 0);
}

tree::TerminalNode* bapelParser::StructPatFieldContext::COLON() {
  return getToken(bapelParser::COLON, 0);
}

bapelParser::PatternContext* bapelParser::StructPatFieldContext::pattern() {
  return getRuleContext<bapelParser::PatternContext>(0);
}

tree::TerminalNode* bapelParser::StructPatFieldContext::AMP() {
  return getToken(bapelParser::AMP, 0);
}


size_t bapelParser::StructPatFieldContext::getRuleIndex() const {
  return bapelParser::RuleStructPatField;
}


antlrcpp::Any bapelParser::StructPatFieldContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitStructPatField(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::StructPatFieldContext* bapelParser::structPatField() {
  StructPatFieldContext *_localctx = _tracker.createInstance<StructPatFieldContext>(_ctx, getState());
  enterRule(_localctx, 140, bapelParser::RuleStructPatField);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    setState(859);
    _errHandler->sync(this);
    switch (getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 96, _ctx)) {
    case 1: {
      enterOuterAlt(_localctx, 1);
      setState(852);
      match(bapelParser::IDENTIFIER);
      setState(853);
      match(bapelParser::COLON);
      setState(854);
      pattern();
      break;
    }

    case 2: {
      enterOuterAlt(_localctx, 2);
      setState(856);
      _errHandler->sync(this);

      _la = _input->LA(1);
      if (_la == bapelParser::AMP) {
        setState(855);
        match(bapelParser::AMP);
      }
      setState(858);
      match(bapelParser::IDENTIFIER);
      break;
    }

    default:
      break;
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- RegionTermContext ------------------------------------------------------------------

bapelParser::RegionTermContext::RegionTermContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}


size_t bapelParser::RegionTermContext::getRuleIndex() const {
  return bapelParser::RuleRegionTerm;
}

void bapelParser::RegionTermContext::copyFrom(RegionTermContext *ctx) {
  ParserRuleContext::copyFrom(ctx);
}

//----------------- SyncRegionTermContext ------------------------------------------------------------------

tree::TerminalNode* bapelParser::SyncRegionTermContext::SYNC() {
  return getToken(bapelParser::SYNC, 0);
}

tree::TerminalNode* bapelParser::SyncRegionTermContext::REGION() {
  return getToken(bapelParser::REGION, 0);
}

std::vector<tree::TerminalNode *> bapelParser::SyncRegionTermContext::IDENTIFIER() {
  return getTokens(bapelParser::IDENTIFIER);
}

tree::TerminalNode* bapelParser::SyncRegionTermContext::IDENTIFIER(size_t i) {
  return getToken(bapelParser::IDENTIFIER, i);
}

tree::TerminalNode* bapelParser::SyncRegionTermContext::COLON() {
  return getToken(bapelParser::COLON, 0);
}

bapelParser::BlockExprContext* bapelParser::SyncRegionTermContext::blockExpr() {
  return getRuleContext<bapelParser::BlockExprContext>(0);
}

bapelParser::CaptureListContext* bapelParser::SyncRegionTermContext::captureList() {
  return getRuleContext<bapelParser::CaptureListContext>(0);
}

bapelParser::SyncRegionTermContext::SyncRegionTermContext(RegionTermContext *ctx) { copyFrom(ctx); }


antlrcpp::Any bapelParser::SyncRegionTermContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitSyncRegionTerm(this);
  else
    return visitor->visitChildren(this);
}
//----------------- LexicalRegionTermContext ------------------------------------------------------------------

tree::TerminalNode* bapelParser::LexicalRegionTermContext::REGION() {
  return getToken(bapelParser::REGION, 0);
}

std::vector<tree::TerminalNode *> bapelParser::LexicalRegionTermContext::IDENTIFIER() {
  return getTokens(bapelParser::IDENTIFIER);
}

tree::TerminalNode* bapelParser::LexicalRegionTermContext::IDENTIFIER(size_t i) {
  return getToken(bapelParser::IDENTIFIER, i);
}

tree::TerminalNode* bapelParser::LexicalRegionTermContext::COLON() {
  return getToken(bapelParser::COLON, 0);
}

bapelParser::BlockExprContext* bapelParser::LexicalRegionTermContext::blockExpr() {
  return getRuleContext<bapelParser::BlockExprContext>(0);
}

bapelParser::LexicalRegionTermContext::LexicalRegionTermContext(RegionTermContext *ctx) { copyFrom(ctx); }


antlrcpp::Any bapelParser::LexicalRegionTermContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitLexicalRegionTerm(this);
  else
    return visitor->visitChildren(this);
}
bapelParser::RegionTermContext* bapelParser::regionTerm() {
  RegionTermContext *_localctx = _tracker.createInstance<RegionTermContext>(_ctx, getState());
  enterRule(_localctx, 142, bapelParser::RuleRegionTerm);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    setState(875);
    _errHandler->sync(this);
    switch (_input->LA(1)) {
      case bapelParser::REGION: {
        _localctx = dynamic_cast<RegionTermContext *>(_tracker.createInstance<bapelParser::LexicalRegionTermContext>(_localctx));
        enterOuterAlt(_localctx, 1);
        setState(861);
        match(bapelParser::REGION);
        setState(862);
        match(bapelParser::IDENTIFIER);
        setState(863);
        match(bapelParser::COLON);
        setState(864);
        match(bapelParser::IDENTIFIER);
        setState(865);
        blockExpr();
        break;
      }

      case bapelParser::SYNC: {
        _localctx = dynamic_cast<RegionTermContext *>(_tracker.createInstance<bapelParser::SyncRegionTermContext>(_localctx));
        enterOuterAlt(_localctx, 2);
        setState(866);
        match(bapelParser::SYNC);
        setState(867);
        match(bapelParser::REGION);
        setState(868);
        match(bapelParser::IDENTIFIER);
        setState(869);
        match(bapelParser::COLON);
        setState(870);
        match(bapelParser::IDENTIFIER);
        setState(872);
        _errHandler->sync(this);

        _la = _input->LA(1);
        if (_la == bapelParser::LBRACKET) {
          setState(871);
          captureList();
        }
        setState(874);
        blockExpr();
        break;
      }

    default:
      throw NoViableAltException(this);
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- BlockExprContext ------------------------------------------------------------------

bapelParser::BlockExprContext::BlockExprContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::BlockExprContext::LBRACE() {
  return getToken(bapelParser::LBRACE, 0);
}

bapelParser::BlockStatementsContext* bapelParser::BlockExprContext::blockStatements() {
  return getRuleContext<bapelParser::BlockStatementsContext>(0);
}

tree::TerminalNode* bapelParser::BlockExprContext::RBRACE() {
  return getToken(bapelParser::RBRACE, 0);
}


size_t bapelParser::BlockExprContext::getRuleIndex() const {
  return bapelParser::RuleBlockExpr;
}


antlrcpp::Any bapelParser::BlockExprContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitBlockExpr(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::BlockExprContext* bapelParser::blockExpr() {
  BlockExprContext *_localctx = _tracker.createInstance<BlockExprContext>(_ctx, getState());
  enterRule(_localctx, 144, bapelParser::RuleBlockExpr);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(877);
    match(bapelParser::LBRACE);
    setState(878);
    blockStatements();
    setState(879);
    match(bapelParser::RBRACE);
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- BlockStatementsContext ------------------------------------------------------------------

bapelParser::BlockStatementsContext::BlockStatementsContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

bapelParser::StatementsContext* bapelParser::BlockStatementsContext::statements() {
  return getRuleContext<bapelParser::StatementsContext>(0);
}

bapelParser::ExpressionWithoutBlockContext* bapelParser::BlockStatementsContext::expressionWithoutBlock() {
  return getRuleContext<bapelParser::ExpressionWithoutBlockContext>(0);
}


size_t bapelParser::BlockStatementsContext::getRuleIndex() const {
  return bapelParser::RuleBlockStatements;
}


antlrcpp::Any bapelParser::BlockStatementsContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitBlockStatements(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::BlockStatementsContext* bapelParser::blockStatements() {
  BlockStatementsContext *_localctx = _tracker.createInstance<BlockStatementsContext>(_ctx, getState());
  enterRule(_localctx, 146, bapelParser::RuleBlockStatements);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    setState(886);
    _errHandler->sync(this);
    switch (getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 100, _ctx)) {
    case 1: {
      enterOuterAlt(_localctx, 1);
      setState(881);
      statements();
      setState(883);
      _errHandler->sync(this);

      _la = _input->LA(1);
      if (((((_la - 15) & ~ 0x3fULL) == 0) &&
        ((1ULL << (_la - 15)) & ((1ULL << (bapelParser::STRUCT - 15))
        | (1ULL << (bapelParser::VARIANT - 15))
        | (1ULL << (bapelParser::RETURN - 15))
        | (1ULL << (bapelParser::BREAK - 15))
        | (1ULL << (bapelParser::CONTINUE - 15))
        | (1ULL << (bapelParser::MINUS - 15))
        | (1ULL << (bapelParser::MUL - 15))
        | (1ULL << (bapelParser::NOT - 15))
        | (1ULL << (bapelParser::AMP - 15))
        | (1ULL << (bapelParser::LPAREN - 15))
        | (1ULL << (bapelParser::IDENTIFIER - 15))
        | (1ULL << (bapelParser::INT_LITERAL - 15))
        | (1ULL << (bapelParser::FLOAT_LITERAL - 15))
        | (1ULL << (bapelParser::RUNE_LITERAL - 15))
        | (1ULL << (bapelParser::STRING_LITERAL - 15)))) != 0)) {
        setState(882);
        expressionWithoutBlock();
      }
      break;
    }

    case 2: {
      enterOuterAlt(_localctx, 2);
      setState(885);
      expressionWithoutBlock();
      break;
    }

    default:
      break;
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- StatementsContext ------------------------------------------------------------------

bapelParser::StatementsContext::StatementsContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

std::vector<bapelParser::StatementContext *> bapelParser::StatementsContext::statement() {
  return getRuleContexts<bapelParser::StatementContext>();
}

bapelParser::StatementContext* bapelParser::StatementsContext::statement(size_t i) {
  return getRuleContext<bapelParser::StatementContext>(i);
}


size_t bapelParser::StatementsContext::getRuleIndex() const {
  return bapelParser::RuleStatements;
}


antlrcpp::Any bapelParser::StatementsContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitStatements(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::StatementsContext* bapelParser::statements() {
  StatementsContext *_localctx = _tracker.createInstance<StatementsContext>(_ctx, getState());
  enterRule(_localctx, 148, bapelParser::RuleStatements);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    size_t alt;
    enterOuterAlt(_localctx, 1);
    setState(889); 
    _errHandler->sync(this);
    alt = 1;
    do {
      switch (alt) {
        case 1: {
              setState(888);
              statement();
              break;
            }

      default:
        throw NoViableAltException(this);
      }
      setState(891); 
      _errHandler->sync(this);
      alt = getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 101, _ctx);
    } while (alt != 2 && alt != atn::ATN::INVALID_ALT_NUMBER);
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- StatementContext ------------------------------------------------------------------

bapelParser::StatementContext::StatementContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

bapelParser::LetStatementContext* bapelParser::StatementContext::letStatement() {
  return getRuleContext<bapelParser::LetStatementContext>(0);
}

bapelParser::ExpressionStatementContext* bapelParser::StatementContext::expressionStatement() {
  return getRuleContext<bapelParser::ExpressionStatementContext>(0);
}


size_t bapelParser::StatementContext::getRuleIndex() const {
  return bapelParser::RuleStatement;
}


antlrcpp::Any bapelParser::StatementContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitStatement(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::StatementContext* bapelParser::statement() {
  StatementContext *_localctx = _tracker.createInstance<StatementContext>(_ctx, getState());
  enterRule(_localctx, 150, bapelParser::RuleStatement);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    setState(895);
    _errHandler->sync(this);
    switch (_input->LA(1)) {
      case bapelParser::LET: {
        enterOuterAlt(_localctx, 1);
        setState(893);
        letStatement();
        break;
      }

      case bapelParser::FN:
      case bapelParser::STRUCT:
      case bapelParser::VARIANT:
      case bapelParser::MATCH:
      case bapelParser::REGION:
      case bapelParser::SYNC:
      case bapelParser::RETURN:
      case bapelParser::IF:
      case bapelParser::FOR:
      case bapelParser::BREAK:
      case bapelParser::CONTINUE:
      case bapelParser::MINUS:
      case bapelParser::MUL:
      case bapelParser::NOT:
      case bapelParser::AMP:
      case bapelParser::LBRACE:
      case bapelParser::LPAREN:
      case bapelParser::IDENTIFIER:
      case bapelParser::INT_LITERAL:
      case bapelParser::FLOAT_LITERAL:
      case bapelParser::RUNE_LITERAL:
      case bapelParser::STRING_LITERAL: {
        enterOuterAlt(_localctx, 2);
        setState(894);
        expressionStatement();
        break;
      }

    default:
      throw NoViableAltException(this);
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- LetStatementContext ------------------------------------------------------------------

bapelParser::LetStatementContext::LetStatementContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::LetStatementContext::LET() {
  return getToken(bapelParser::LET, 0);
}

bapelParser::PatternContext* bapelParser::LetStatementContext::pattern() {
  return getRuleContext<bapelParser::PatternContext>(0);
}

tree::TerminalNode* bapelParser::LetStatementContext::ASSIGN() {
  return getToken(bapelParser::ASSIGN, 0);
}

bapelParser::ExpressionContext* bapelParser::LetStatementContext::expression() {
  return getRuleContext<bapelParser::ExpressionContext>(0);
}

tree::TerminalNode* bapelParser::LetStatementContext::SEMI() {
  return getToken(bapelParser::SEMI, 0);
}

tree::TerminalNode* bapelParser::LetStatementContext::COLON() {
  return getToken(bapelParser::COLON, 0);
}

bapelParser::Type_Context* bapelParser::LetStatementContext::type_() {
  return getRuleContext<bapelParser::Type_Context>(0);
}


size_t bapelParser::LetStatementContext::getRuleIndex() const {
  return bapelParser::RuleLetStatement;
}


antlrcpp::Any bapelParser::LetStatementContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitLetStatement(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::LetStatementContext* bapelParser::letStatement() {
  LetStatementContext *_localctx = _tracker.createInstance<LetStatementContext>(_ctx, getState());
  enterRule(_localctx, 152, bapelParser::RuleLetStatement);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(897);
    match(bapelParser::LET);
    setState(898);
    pattern();
    setState(901);
    _errHandler->sync(this);

    _la = _input->LA(1);
    if (_la == bapelParser::COLON) {
      setState(899);
      match(bapelParser::COLON);
      setState(900);
      type_();
    }
    setState(903);
    match(bapelParser::ASSIGN);
    setState(904);
    expression();
    setState(905);
    match(bapelParser::SEMI);
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- ExpressionStatementContext ------------------------------------------------------------------

bapelParser::ExpressionStatementContext::ExpressionStatementContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

bapelParser::ExpressionWithoutBlockContext* bapelParser::ExpressionStatementContext::expressionWithoutBlock() {
  return getRuleContext<bapelParser::ExpressionWithoutBlockContext>(0);
}

tree::TerminalNode* bapelParser::ExpressionStatementContext::SEMI() {
  return getToken(bapelParser::SEMI, 0);
}

bapelParser::ExpressionWithBlockContext* bapelParser::ExpressionStatementContext::expressionWithBlock() {
  return getRuleContext<bapelParser::ExpressionWithBlockContext>(0);
}


size_t bapelParser::ExpressionStatementContext::getRuleIndex() const {
  return bapelParser::RuleExpressionStatement;
}


antlrcpp::Any bapelParser::ExpressionStatementContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitExpressionStatement(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::ExpressionStatementContext* bapelParser::expressionStatement() {
  ExpressionStatementContext *_localctx = _tracker.createInstance<ExpressionStatementContext>(_ctx, getState());
  enterRule(_localctx, 154, bapelParser::RuleExpressionStatement);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    setState(914);
    _errHandler->sync(this);
    switch (_input->LA(1)) {
      case bapelParser::STRUCT:
      case bapelParser::VARIANT:
      case bapelParser::RETURN:
      case bapelParser::BREAK:
      case bapelParser::CONTINUE:
      case bapelParser::MINUS:
      case bapelParser::MUL:
      case bapelParser::NOT:
      case bapelParser::AMP:
      case bapelParser::LPAREN:
      case bapelParser::IDENTIFIER:
      case bapelParser::INT_LITERAL:
      case bapelParser::FLOAT_LITERAL:
      case bapelParser::RUNE_LITERAL:
      case bapelParser::STRING_LITERAL: {
        enterOuterAlt(_localctx, 1);
        setState(907);
        expressionWithoutBlock();
        setState(908);
        match(bapelParser::SEMI);
        break;
      }

      case bapelParser::FN:
      case bapelParser::MATCH:
      case bapelParser::REGION:
      case bapelParser::SYNC:
      case bapelParser::IF:
      case bapelParser::FOR:
      case bapelParser::LBRACE: {
        enterOuterAlt(_localctx, 2);
        setState(910);
        expressionWithBlock();
        setState(912);
        _errHandler->sync(this);

        _la = _input->LA(1);
        if (_la == bapelParser::SEMI) {
          setState(911);
          match(bapelParser::SEMI);
        }
        break;
      }

    default:
      throw NoViableAltException(this);
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- OperatorExprContext ------------------------------------------------------------------

bapelParser::OperatorExprContext::OperatorExprContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}


size_t bapelParser::OperatorExprContext::getRuleIndex() const {
  return bapelParser::RuleOperatorExpr;
}

void bapelParser::OperatorExprContext::copyFrom(OperatorExprContext *ctx) {
  ParserRuleContext::copyFrom(ctx);
}

//----------------- OpBinaryContext ------------------------------------------------------------------

std::vector<bapelParser::OperatorExprContext *> bapelParser::OpBinaryContext::operatorExpr() {
  return getRuleContexts<bapelParser::OperatorExprContext>();
}

bapelParser::OperatorExprContext* bapelParser::OpBinaryContext::operatorExpr(size_t i) {
  return getRuleContext<bapelParser::OperatorExprContext>(i);
}

tree::TerminalNode* bapelParser::OpBinaryContext::MUL() {
  return getToken(bapelParser::MUL, 0);
}

tree::TerminalNode* bapelParser::OpBinaryContext::DIV() {
  return getToken(bapelParser::DIV, 0);
}

tree::TerminalNode* bapelParser::OpBinaryContext::MOD() {
  return getToken(bapelParser::MOD, 0);
}

bapelParser::TypeApplicativeArgsContext* bapelParser::OpBinaryContext::typeApplicativeArgs() {
  return getRuleContext<bapelParser::TypeApplicativeArgsContext>(0);
}

tree::TerminalNode* bapelParser::OpBinaryContext::PLUS() {
  return getToken(bapelParser::PLUS, 0);
}

tree::TerminalNode* bapelParser::OpBinaryContext::MINUS() {
  return getToken(bapelParser::MINUS, 0);
}

tree::TerminalNode* bapelParser::OpBinaryContext::GT() {
  return getToken(bapelParser::GT, 0);
}

tree::TerminalNode* bapelParser::OpBinaryContext::GE() {
  return getToken(bapelParser::GE, 0);
}

tree::TerminalNode* bapelParser::OpBinaryContext::LT() {
  return getToken(bapelParser::LT, 0);
}

tree::TerminalNode* bapelParser::OpBinaryContext::LE() {
  return getToken(bapelParser::LE, 0);
}

tree::TerminalNode* bapelParser::OpBinaryContext::NE() {
  return getToken(bapelParser::NE, 0);
}

tree::TerminalNode* bapelParser::OpBinaryContext::EQ() {
  return getToken(bapelParser::EQ, 0);
}

tree::TerminalNode* bapelParser::OpBinaryContext::AND() {
  return getToken(bapelParser::AND, 0);
}

tree::TerminalNode* bapelParser::OpBinaryContext::OR() {
  return getToken(bapelParser::OR, 0);
}

bapelParser::OpBinaryContext::OpBinaryContext(OperatorExprContext *ctx) { copyFrom(ctx); }


antlrcpp::Any bapelParser::OpBinaryContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitOpBinary(this);
  else
    return visitor->visitChildren(this);
}
//----------------- OpApplicativeContext ------------------------------------------------------------------

bapelParser::ApplicativeExprContext* bapelParser::OpApplicativeContext::applicativeExpr() {
  return getRuleContext<bapelParser::ApplicativeExprContext>(0);
}

bapelParser::OpApplicativeContext::OpApplicativeContext(OperatorExprContext *ctx) { copyFrom(ctx); }


antlrcpp::Any bapelParser::OpApplicativeContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitOpApplicative(this);
  else
    return visitor->visitChildren(this);
}
//----------------- OpUnaryContext ------------------------------------------------------------------

bapelParser::OperatorExprContext* bapelParser::OpUnaryContext::operatorExpr() {
  return getRuleContext<bapelParser::OperatorExprContext>(0);
}

tree::TerminalNode* bapelParser::OpUnaryContext::NOT() {
  return getToken(bapelParser::NOT, 0);
}

tree::TerminalNode* bapelParser::OpUnaryContext::MINUS() {
  return getToken(bapelParser::MINUS, 0);
}

bapelParser::TypeApplicativeArgsContext* bapelParser::OpUnaryContext::typeApplicativeArgs() {
  return getRuleContext<bapelParser::TypeApplicativeArgsContext>(0);
}

bapelParser::OpUnaryContext::OpUnaryContext(OperatorExprContext *ctx) { copyFrom(ctx); }


antlrcpp::Any bapelParser::OpUnaryContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitOpUnary(this);
  else
    return visitor->visitChildren(this);
}
//----------------- OpIsContext ------------------------------------------------------------------

bapelParser::OperatorExprContext* bapelParser::OpIsContext::operatorExpr() {
  return getRuleContext<bapelParser::OperatorExprContext>(0);
}

tree::TerminalNode* bapelParser::OpIsContext::IS() {
  return getToken(bapelParser::IS, 0);
}

bapelParser::IdContext* bapelParser::OpIsContext::id() {
  return getRuleContext<bapelParser::IdContext>(0);
}

bapelParser::PatternContext* bapelParser::OpIsContext::pattern() {
  return getRuleContext<bapelParser::PatternContext>(0);
}

bapelParser::OpIsContext::OpIsContext(OperatorExprContext *ctx) { copyFrom(ctx); }


antlrcpp::Any bapelParser::OpIsContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitOpIs(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::OperatorExprContext* bapelParser::operatorExpr() {
   return operatorExpr(0);
}

bapelParser::OperatorExprContext* bapelParser::operatorExpr(int precedence) {
  ParserRuleContext *parentContext = _ctx;
  size_t parentState = getState();
  bapelParser::OperatorExprContext *_localctx = _tracker.createInstance<OperatorExprContext>(_ctx, parentState);
  bapelParser::OperatorExprContext *previousContext = _localctx;
  (void)previousContext; // Silence compiler, in case the context is not used by generated code.
  size_t startState = 156;
  enterRecursionRule(_localctx, 156, bapelParser::RuleOperatorExpr, precedence);

    size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    unrollRecursionContexts(parentContext);
  });
  try {
    size_t alt;
    enterOuterAlt(_localctx, 1);
    setState(923);
    _errHandler->sync(this);
    switch (_input->LA(1)) {
      case bapelParser::STRUCT:
      case bapelParser::VARIANT:
      case bapelParser::MUL:
      case bapelParser::AMP:
      case bapelParser::LPAREN:
      case bapelParser::IDENTIFIER:
      case bapelParser::INT_LITERAL:
      case bapelParser::FLOAT_LITERAL:
      case bapelParser::RUNE_LITERAL:
      case bapelParser::STRING_LITERAL: {
        _localctx = _tracker.createInstance<OpApplicativeContext>(_localctx);
        _ctx = _localctx;
        previousContext = _localctx;

        setState(917);
        applicativeExpr(0);
        break;
      }

      case bapelParser::MINUS:
      case bapelParser::NOT: {
        _localctx = _tracker.createInstance<OpUnaryContext>(_localctx);
        _ctx = _localctx;
        previousContext = _localctx;
        setState(918);
        dynamic_cast<OpUnaryContext *>(_localctx)->op = _input->LT(1);
        _la = _input->LA(1);
        if (!(_la == bapelParser::MINUS

        || _la == bapelParser::NOT)) {
          dynamic_cast<OpUnaryContext *>(_localctx)->op = _errHandler->recoverInline(this);
        }
        else {
          _errHandler->reportMatch(this);
          consume();
        }
        setState(920);
        _errHandler->sync(this);

        _la = _input->LA(1);
        if (_la == bapelParser::LBRACKET) {
          setState(919);
          typeApplicativeArgs();
        }
        setState(922);
        operatorExpr(8);
        break;
      }

    default:
      throw NoViableAltException(this);
    }
    _ctx->stop = _input->LT(-1);
    setState(963);
    _errHandler->sync(this);
    alt = getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 114, _ctx);
    while (alt != 2 && alt != atn::ATN::INVALID_ALT_NUMBER) {
      if (alt == 1) {
        if (!_parseListeners.empty())
          triggerExitRuleEvent();
        previousContext = _localctx;
        setState(961);
        _errHandler->sync(this);
        switch (getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 113, _ctx)) {
        case 1: {
          auto newContext = _tracker.createInstance<OpBinaryContext>(_tracker.createInstance<OperatorExprContext>(parentContext, parentState));
          _localctx = newContext;
          pushNewRecursionContext(newContext, startState, RuleOperatorExpr);
          setState(925);

          if (!(precpred(_ctx, 7))) throw FailedPredicateException(this, "precpred(_ctx, 7)");
          setState(926);
          dynamic_cast<OpBinaryContext *>(_localctx)->op = _input->LT(1);
          _la = _input->LA(1);
          if (!((((_la & ~ 0x3fULL) == 0) &&
            ((1ULL << _la) & ((1ULL << bapelParser::MUL)
            | (1ULL << bapelParser::DIV)
            | (1ULL << bapelParser::MOD))) != 0))) {
            dynamic_cast<OpBinaryContext *>(_localctx)->op = _errHandler->recoverInline(this);
          }
          else {
            _errHandler->reportMatch(this);
            consume();
          }
          setState(928);
          _errHandler->sync(this);

          _la = _input->LA(1);
          if (_la == bapelParser::LBRACKET) {
            setState(927);
            typeApplicativeArgs();
          }
          setState(930);
          operatorExpr(8);
          break;
        }

        case 2: {
          auto newContext = _tracker.createInstance<OpBinaryContext>(_tracker.createInstance<OperatorExprContext>(parentContext, parentState));
          _localctx = newContext;
          pushNewRecursionContext(newContext, startState, RuleOperatorExpr);
          setState(931);

          if (!(precpred(_ctx, 6))) throw FailedPredicateException(this, "precpred(_ctx, 6)");
          setState(932);
          dynamic_cast<OpBinaryContext *>(_localctx)->op = _input->LT(1);
          _la = _input->LA(1);
          if (!(_la == bapelParser::PLUS

          || _la == bapelParser::MINUS)) {
            dynamic_cast<OpBinaryContext *>(_localctx)->op = _errHandler->recoverInline(this);
          }
          else {
            _errHandler->reportMatch(this);
            consume();
          }
          setState(934);
          _errHandler->sync(this);

          _la = _input->LA(1);
          if (_la == bapelParser::LBRACKET) {
            setState(933);
            typeApplicativeArgs();
          }
          setState(936);
          operatorExpr(7);
          break;
        }

        case 3: {
          auto newContext = _tracker.createInstance<OpBinaryContext>(_tracker.createInstance<OperatorExprContext>(parentContext, parentState));
          _localctx = newContext;
          pushNewRecursionContext(newContext, startState, RuleOperatorExpr);
          setState(937);

          if (!(precpred(_ctx, 5))) throw FailedPredicateException(this, "precpred(_ctx, 5)");
          setState(938);
          dynamic_cast<OpBinaryContext *>(_localctx)->op = _input->LT(1);
          _la = _input->LA(1);
          if (!((((_la & ~ 0x3fULL) == 0) &&
            ((1ULL << _la) & ((1ULL << bapelParser::GE)
            | (1ULL << bapelParser::LE)
            | (1ULL << bapelParser::GT)
            | (1ULL << bapelParser::LT))) != 0))) {
            dynamic_cast<OpBinaryContext *>(_localctx)->op = _errHandler->recoverInline(this);
          }
          else {
            _errHandler->reportMatch(this);
            consume();
          }
          setState(940);
          _errHandler->sync(this);

          _la = _input->LA(1);
          if (_la == bapelParser::LBRACKET) {
            setState(939);
            typeApplicativeArgs();
          }
          setState(942);
          operatorExpr(6);
          break;
        }

        case 4: {
          auto newContext = _tracker.createInstance<OpBinaryContext>(_tracker.createInstance<OperatorExprContext>(parentContext, parentState));
          _localctx = newContext;
          pushNewRecursionContext(newContext, startState, RuleOperatorExpr);
          setState(943);

          if (!(precpred(_ctx, 4))) throw FailedPredicateException(this, "precpred(_ctx, 4)");
          setState(944);
          dynamic_cast<OpBinaryContext *>(_localctx)->op = _input->LT(1);
          _la = _input->LA(1);
          if (!(_la == bapelParser::NE

          || _la == bapelParser::EQ)) {
            dynamic_cast<OpBinaryContext *>(_localctx)->op = _errHandler->recoverInline(this);
          }
          else {
            _errHandler->reportMatch(this);
            consume();
          }
          setState(946);
          _errHandler->sync(this);

          _la = _input->LA(1);
          if (_la == bapelParser::LBRACKET) {
            setState(945);
            typeApplicativeArgs();
          }
          setState(948);
          operatorExpr(5);
          break;
        }

        case 5: {
          auto newContext = _tracker.createInstance<OpBinaryContext>(_tracker.createInstance<OperatorExprContext>(parentContext, parentState));
          _localctx = newContext;
          pushNewRecursionContext(newContext, startState, RuleOperatorExpr);
          setState(949);

          if (!(precpred(_ctx, 2))) throw FailedPredicateException(this, "precpred(_ctx, 2)");
          setState(950);
          dynamic_cast<OpBinaryContext *>(_localctx)->op = match(bapelParser::AND);
          setState(951);
          operatorExpr(3);
          break;
        }

        case 6: {
          auto newContext = _tracker.createInstance<OpBinaryContext>(_tracker.createInstance<OperatorExprContext>(parentContext, parentState));
          _localctx = newContext;
          pushNewRecursionContext(newContext, startState, RuleOperatorExpr);
          setState(952);

          if (!(precpred(_ctx, 1))) throw FailedPredicateException(this, "precpred(_ctx, 1)");
          setState(953);
          dynamic_cast<OpBinaryContext *>(_localctx)->op = match(bapelParser::OR);
          setState(954);
          operatorExpr(2);
          break;
        }

        case 7: {
          auto newContext = _tracker.createInstance<OpIsContext>(_tracker.createInstance<OperatorExprContext>(parentContext, parentState));
          _localctx = newContext;
          pushNewRecursionContext(newContext, startState, RuleOperatorExpr);
          setState(955);

          if (!(precpred(_ctx, 3))) throw FailedPredicateException(this, "precpred(_ctx, 3)");
          setState(956);
          match(bapelParser::IS);
          setState(957);
          id();
          setState(959);
          _errHandler->sync(this);

          switch (getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 112, _ctx)) {
          case 1: {
            setState(958);
            pattern();
            break;
          }

          default:
            break;
          }
          break;
        }

        default:
          break;
        } 
      }
      setState(965);
      _errHandler->sync(this);
      alt = getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 114, _ctx);
    }
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }
  return _localctx;
}

//----------------- ApplicativeExprContext ------------------------------------------------------------------

bapelParser::ApplicativeExprContext::ApplicativeExprContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

bapelParser::TypeApplicativeExprContext* bapelParser::ApplicativeExprContext::typeApplicativeExpr() {
  return getRuleContext<bapelParser::TypeApplicativeExprContext>(0);
}

bapelParser::ApplicativeExprContext* bapelParser::ApplicativeExprContext::applicativeExpr() {
  return getRuleContext<bapelParser::ApplicativeExprContext>(0);
}

bapelParser::BasePrimaryExprContext* bapelParser::ApplicativeExprContext::basePrimaryExpr() {
  return getRuleContext<bapelParser::BasePrimaryExprContext>(0);
}

tree::TerminalNode* bapelParser::ApplicativeExprContext::QUESTION() {
  return getToken(bapelParser::QUESTION, 0);
}


size_t bapelParser::ApplicativeExprContext::getRuleIndex() const {
  return bapelParser::RuleApplicativeExpr;
}


antlrcpp::Any bapelParser::ApplicativeExprContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitApplicativeExpr(this);
  else
    return visitor->visitChildren(this);
}


bapelParser::ApplicativeExprContext* bapelParser::applicativeExpr() {
   return applicativeExpr(0);
}

bapelParser::ApplicativeExprContext* bapelParser::applicativeExpr(int precedence) {
  ParserRuleContext *parentContext = _ctx;
  size_t parentState = getState();
  bapelParser::ApplicativeExprContext *_localctx = _tracker.createInstance<ApplicativeExprContext>(_ctx, parentState);
  bapelParser::ApplicativeExprContext *previousContext = _localctx;
  (void)previousContext; // Silence compiler, in case the context is not used by generated code.
  size_t startState = 158;
  enterRecursionRule(_localctx, 158, bapelParser::RuleApplicativeExpr, precedence);

    

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    unrollRecursionContexts(parentContext);
  });
  try {
    size_t alt;
    enterOuterAlt(_localctx, 1);
    setState(967);
    typeApplicativeExpr();
    _ctx->stop = _input->LT(-1);
    setState(975);
    _errHandler->sync(this);
    alt = getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 116, _ctx);
    while (alt != 2 && alt != atn::ATN::INVALID_ALT_NUMBER) {
      if (alt == 1) {
        if (!_parseListeners.empty())
          triggerExitRuleEvent();
        previousContext = _localctx;
        setState(973);
        _errHandler->sync(this);
        switch (getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 115, _ctx)) {
        case 1: {
          _localctx = _tracker.createInstance<ApplicativeExprContext>(parentContext, parentState);
          pushNewRecursionContext(_localctx, startState, RuleApplicativeExpr);
          setState(969);

          if (!(precpred(_ctx, 3))) throw FailedPredicateException(this, "precpred(_ctx, 3)");
          setState(970);
          basePrimaryExpr();
          break;
        }

        case 2: {
          _localctx = _tracker.createInstance<ApplicativeExprContext>(parentContext, parentState);
          pushNewRecursionContext(_localctx, startState, RuleApplicativeExpr);
          setState(971);

          if (!(precpred(_ctx, 2))) throw FailedPredicateException(this, "precpred(_ctx, 2)");
          setState(972);
          match(bapelParser::QUESTION);
          break;
        }

        default:
          break;
        } 
      }
      setState(977);
      _errHandler->sync(this);
      alt = getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 116, _ctx);
    }
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }
  return _localctx;
}

//----------------- TypeApplicativeExprContext ------------------------------------------------------------------

bapelParser::TypeApplicativeExprContext::TypeApplicativeExprContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

bapelParser::PrimaryExprContext* bapelParser::TypeApplicativeExprContext::primaryExpr() {
  return getRuleContext<bapelParser::PrimaryExprContext>(0);
}

bapelParser::TypeApplicativeArgsContext* bapelParser::TypeApplicativeExprContext::typeApplicativeArgs() {
  return getRuleContext<bapelParser::TypeApplicativeArgsContext>(0);
}


size_t bapelParser::TypeApplicativeExprContext::getRuleIndex() const {
  return bapelParser::RuleTypeApplicativeExpr;
}


antlrcpp::Any bapelParser::TypeApplicativeExprContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitTypeApplicativeExpr(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::TypeApplicativeExprContext* bapelParser::typeApplicativeExpr() {
  TypeApplicativeExprContext *_localctx = _tracker.createInstance<TypeApplicativeExprContext>(_ctx, getState());
  enterRule(_localctx, 160, bapelParser::RuleTypeApplicativeExpr);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    setState(982);
    _errHandler->sync(this);
    switch (getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 117, _ctx)) {
    case 1: {
      enterOuterAlt(_localctx, 1);
      setState(978);
      primaryExpr();
      setState(979);
      typeApplicativeArgs();
      break;
    }

    case 2: {
      enterOuterAlt(_localctx, 2);
      setState(981);
      primaryExpr();
      break;
    }

    default:
      break;
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- TypeApplicativeArgsContext ------------------------------------------------------------------

bapelParser::TypeApplicativeArgsContext::TypeApplicativeArgsContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::TypeApplicativeArgsContext::LBRACKET() {
  return getToken(bapelParser::LBRACKET, 0);
}

std::vector<bapelParser::Type_Context *> bapelParser::TypeApplicativeArgsContext::type_() {
  return getRuleContexts<bapelParser::Type_Context>();
}

bapelParser::Type_Context* bapelParser::TypeApplicativeArgsContext::type_(size_t i) {
  return getRuleContext<bapelParser::Type_Context>(i);
}

tree::TerminalNode* bapelParser::TypeApplicativeArgsContext::RBRACKET() {
  return getToken(bapelParser::RBRACKET, 0);
}

std::vector<tree::TerminalNode *> bapelParser::TypeApplicativeArgsContext::COMMA() {
  return getTokens(bapelParser::COMMA);
}

tree::TerminalNode* bapelParser::TypeApplicativeArgsContext::COMMA(size_t i) {
  return getToken(bapelParser::COMMA, i);
}


size_t bapelParser::TypeApplicativeArgsContext::getRuleIndex() const {
  return bapelParser::RuleTypeApplicativeArgs;
}


antlrcpp::Any bapelParser::TypeApplicativeArgsContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitTypeApplicativeArgs(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::TypeApplicativeArgsContext* bapelParser::typeApplicativeArgs() {
  TypeApplicativeArgsContext *_localctx = _tracker.createInstance<TypeApplicativeArgsContext>(_ctx, getState());
  enterRule(_localctx, 162, bapelParser::RuleTypeApplicativeArgs);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(984);
    match(bapelParser::LBRACKET);
    setState(985);
    type_();
    setState(990);
    _errHandler->sync(this);
    _la = _input->LA(1);
    while (_la == bapelParser::COMMA) {
      setState(986);
      match(bapelParser::COMMA);
      setState(987);
      type_();
      setState(992);
      _errHandler->sync(this);
      _la = _input->LA(1);
    }
    setState(993);
    match(bapelParser::RBRACKET);
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- BasePrimaryExprContext ------------------------------------------------------------------

bapelParser::BasePrimaryExprContext::BasePrimaryExprContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::BasePrimaryExprContext::AMP() {
  return getToken(bapelParser::AMP, 0);
}

bapelParser::ProjectionExprContext* bapelParser::BasePrimaryExprContext::projectionExpr() {
  return getRuleContext<bapelParser::ProjectionExprContext>(0);
}

tree::TerminalNode* bapelParser::BasePrimaryExprContext::INT_LITERAL() {
  return getToken(bapelParser::INT_LITERAL, 0);
}

tree::TerminalNode* bapelParser::BasePrimaryExprContext::FLOAT_LITERAL() {
  return getToken(bapelParser::FLOAT_LITERAL, 0);
}


size_t bapelParser::BasePrimaryExprContext::getRuleIndex() const {
  return bapelParser::RuleBasePrimaryExpr;
}


antlrcpp::Any bapelParser::BasePrimaryExprContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitBasePrimaryExpr(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::BasePrimaryExprContext* bapelParser::basePrimaryExpr() {
  BasePrimaryExprContext *_localctx = _tracker.createInstance<BasePrimaryExprContext>(_ctx, getState());
  enterRule(_localctx, 164, bapelParser::RuleBasePrimaryExpr);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    setState(1000);
    _errHandler->sync(this);
    switch (_input->LA(1)) {
      case bapelParser::AMP: {
        enterOuterAlt(_localctx, 1);
        setState(995);
        match(bapelParser::AMP);
        setState(996);
        projectionExpr(0);
        break;
      }

      case bapelParser::STRUCT:
      case bapelParser::VARIANT:
      case bapelParser::LPAREN:
      case bapelParser::IDENTIFIER:
      case bapelParser::RUNE_LITERAL:
      case bapelParser::STRING_LITERAL: {
        enterOuterAlt(_localctx, 2);
        setState(997);
        projectionExpr(0);
        break;
      }

      case bapelParser::INT_LITERAL: {
        enterOuterAlt(_localctx, 3);
        setState(998);
        match(bapelParser::INT_LITERAL);
        break;
      }

      case bapelParser::FLOAT_LITERAL: {
        enterOuterAlt(_localctx, 4);
        setState(999);
        match(bapelParser::FLOAT_LITERAL);
        break;
      }

    default:
      throw NoViableAltException(this);
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- PrimaryExprContext ------------------------------------------------------------------

bapelParser::PrimaryExprContext::PrimaryExprContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::PrimaryExprContext::MUL() {
  return getToken(bapelParser::MUL, 0);
}

bapelParser::PrimaryExprContext* bapelParser::PrimaryExprContext::primaryExpr() {
  return getRuleContext<bapelParser::PrimaryExprContext>(0);
}

bapelParser::BasePrimaryExprContext* bapelParser::PrimaryExprContext::basePrimaryExpr() {
  return getRuleContext<bapelParser::BasePrimaryExprContext>(0);
}


size_t bapelParser::PrimaryExprContext::getRuleIndex() const {
  return bapelParser::RulePrimaryExpr;
}


antlrcpp::Any bapelParser::PrimaryExprContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitPrimaryExpr(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::PrimaryExprContext* bapelParser::primaryExpr() {
  PrimaryExprContext *_localctx = _tracker.createInstance<PrimaryExprContext>(_ctx, getState());
  enterRule(_localctx, 166, bapelParser::RulePrimaryExpr);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    setState(1005);
    _errHandler->sync(this);
    switch (_input->LA(1)) {
      case bapelParser::MUL: {
        enterOuterAlt(_localctx, 1);
        setState(1002);
        match(bapelParser::MUL);
        setState(1003);
        primaryExpr();
        break;
      }

      case bapelParser::STRUCT:
      case bapelParser::VARIANT:
      case bapelParser::AMP:
      case bapelParser::LPAREN:
      case bapelParser::IDENTIFIER:
      case bapelParser::INT_LITERAL:
      case bapelParser::FLOAT_LITERAL:
      case bapelParser::RUNE_LITERAL:
      case bapelParser::STRING_LITERAL: {
        enterOuterAlt(_localctx, 2);
        setState(1004);
        basePrimaryExpr();
        break;
      }

    default:
      throw NoViableAltException(this);
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- ProjectionExprContext ------------------------------------------------------------------

bapelParser::ProjectionExprContext::ProjectionExprContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

bapelParser::DerefExprContext* bapelParser::ProjectionExprContext::derefExpr() {
  return getRuleContext<bapelParser::DerefExprContext>(0);
}

bapelParser::ProjectionExprContext* bapelParser::ProjectionExprContext::projectionExpr() {
  return getRuleContext<bapelParser::ProjectionExprContext>(0);
}

tree::TerminalNode* bapelParser::ProjectionExprContext::DOT() {
  return getToken(bapelParser::DOT, 0);
}

tree::TerminalNode* bapelParser::ProjectionExprContext::INT_LITERAL() {
  return getToken(bapelParser::INT_LITERAL, 0);
}

tree::TerminalNode* bapelParser::ProjectionExprContext::IDENTIFIER() {
  return getToken(bapelParser::IDENTIFIER, 0);
}


size_t bapelParser::ProjectionExprContext::getRuleIndex() const {
  return bapelParser::RuleProjectionExpr;
}


antlrcpp::Any bapelParser::ProjectionExprContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitProjectionExpr(this);
  else
    return visitor->visitChildren(this);
}


bapelParser::ProjectionExprContext* bapelParser::projectionExpr() {
   return projectionExpr(0);
}

bapelParser::ProjectionExprContext* bapelParser::projectionExpr(int precedence) {
  ParserRuleContext *parentContext = _ctx;
  size_t parentState = getState();
  bapelParser::ProjectionExprContext *_localctx = _tracker.createInstance<ProjectionExprContext>(_ctx, parentState);
  bapelParser::ProjectionExprContext *previousContext = _localctx;
  (void)previousContext; // Silence compiler, in case the context is not used by generated code.
  size_t startState = 168;
  enterRecursionRule(_localctx, 168, bapelParser::RuleProjectionExpr, precedence);

    

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    unrollRecursionContexts(parentContext);
  });
  try {
    size_t alt;
    enterOuterAlt(_localctx, 1);
    setState(1008);
    derefExpr();
    _ctx->stop = _input->LT(-1);
    setState(1018);
    _errHandler->sync(this);
    alt = getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 122, _ctx);
    while (alt != 2 && alt != atn::ATN::INVALID_ALT_NUMBER) {
      if (alt == 1) {
        if (!_parseListeners.empty())
          triggerExitRuleEvent();
        previousContext = _localctx;
        setState(1016);
        _errHandler->sync(this);
        switch (getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 121, _ctx)) {
        case 1: {
          _localctx = _tracker.createInstance<ProjectionExprContext>(parentContext, parentState);
          pushNewRecursionContext(_localctx, startState, RuleProjectionExpr);
          setState(1010);

          if (!(precpred(_ctx, 3))) throw FailedPredicateException(this, "precpred(_ctx, 3)");
          setState(1011);
          match(bapelParser::DOT);
          setState(1012);
          match(bapelParser::INT_LITERAL);
          break;
        }

        case 2: {
          _localctx = _tracker.createInstance<ProjectionExprContext>(parentContext, parentState);
          pushNewRecursionContext(_localctx, startState, RuleProjectionExpr);
          setState(1013);

          if (!(precpred(_ctx, 2))) throw FailedPredicateException(this, "precpred(_ctx, 2)");
          setState(1014);
          match(bapelParser::DOT);
          setState(1015);
          match(bapelParser::IDENTIFIER);
          break;
        }

        default:
          break;
        } 
      }
      setState(1020);
      _errHandler->sync(this);
      alt = getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 122, _ctx);
    }
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }
  return _localctx;
}

//----------------- DerefExprContext ------------------------------------------------------------------

bapelParser::DerefExprContext::DerefExprContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

bapelParser::InjectionExprContext* bapelParser::DerefExprContext::injectionExpr() {
  return getRuleContext<bapelParser::InjectionExprContext>(0);
}

tree::TerminalNode* bapelParser::DerefExprContext::RUNE_LITERAL() {
  return getToken(bapelParser::RUNE_LITERAL, 0);
}

tree::TerminalNode* bapelParser::DerefExprContext::STRING_LITERAL() {
  return getToken(bapelParser::STRING_LITERAL, 0);
}

bapelParser::StructExprContext* bapelParser::DerefExprContext::structExpr() {
  return getRuleContext<bapelParser::StructExprContext>(0);
}

bapelParser::ParenExprContext* bapelParser::DerefExprContext::parenExpr() {
  return getRuleContext<bapelParser::ParenExprContext>(0);
}

bapelParser::VarExprContext* bapelParser::DerefExprContext::varExpr() {
  return getRuleContext<bapelParser::VarExprContext>(0);
}


size_t bapelParser::DerefExprContext::getRuleIndex() const {
  return bapelParser::RuleDerefExpr;
}


antlrcpp::Any bapelParser::DerefExprContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitDerefExpr(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::DerefExprContext* bapelParser::derefExpr() {
  DerefExprContext *_localctx = _tracker.createInstance<DerefExprContext>(_ctx, getState());
  enterRule(_localctx, 170, bapelParser::RuleDerefExpr);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    setState(1027);
    _errHandler->sync(this);
    switch (getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 123, _ctx)) {
    case 1: {
      enterOuterAlt(_localctx, 1);
      setState(1021);
      injectionExpr();
      break;
    }

    case 2: {
      enterOuterAlt(_localctx, 2);
      setState(1022);
      match(bapelParser::RUNE_LITERAL);
      break;
    }

    case 3: {
      enterOuterAlt(_localctx, 3);
      setState(1023);
      match(bapelParser::STRING_LITERAL);
      break;
    }

    case 4: {
      enterOuterAlt(_localctx, 4);
      setState(1024);
      structExpr();
      break;
    }

    case 5: {
      enterOuterAlt(_localctx, 5);
      setState(1025);
      parenExpr();
      break;
    }

    case 6: {
      enterOuterAlt(_localctx, 6);
      setState(1026);
      varExpr();
      break;
    }

    default:
      break;
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- ParenExprContext ------------------------------------------------------------------

bapelParser::ParenExprContext::ParenExprContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::ParenExprContext::LPAREN() {
  return getToken(bapelParser::LPAREN, 0);
}

tree::TerminalNode* bapelParser::ParenExprContext::RPAREN() {
  return getToken(bapelParser::RPAREN, 0);
}

std::vector<bapelParser::ExpressionContext *> bapelParser::ParenExprContext::expression() {
  return getRuleContexts<bapelParser::ExpressionContext>();
}

bapelParser::ExpressionContext* bapelParser::ParenExprContext::expression(size_t i) {
  return getRuleContext<bapelParser::ExpressionContext>(i);
}

std::vector<tree::TerminalNode *> bapelParser::ParenExprContext::COMMA() {
  return getTokens(bapelParser::COMMA);
}

tree::TerminalNode* bapelParser::ParenExprContext::COMMA(size_t i) {
  return getToken(bapelParser::COMMA, i);
}


size_t bapelParser::ParenExprContext::getRuleIndex() const {
  return bapelParser::RuleParenExpr;
}


antlrcpp::Any bapelParser::ParenExprContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitParenExpr(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::ParenExprContext* bapelParser::parenExpr() {
  ParenExprContext *_localctx = _tracker.createInstance<ParenExprContext>(_ctx, getState());
  enterRule(_localctx, 172, bapelParser::RuleParenExpr);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(1029);
    match(bapelParser::LPAREN);
    setState(1038);
    _errHandler->sync(this);

    _la = _input->LA(1);
    if (((((_la - 12) & ~ 0x3fULL) == 0) &&
      ((1ULL << (_la - 12)) & ((1ULL << (bapelParser::FN - 12))
      | (1ULL << (bapelParser::STRUCT - 12))
      | (1ULL << (bapelParser::VARIANT - 12))
      | (1ULL << (bapelParser::MATCH - 12))
      | (1ULL << (bapelParser::REGION - 12))
      | (1ULL << (bapelParser::SYNC - 12))
      | (1ULL << (bapelParser::RETURN - 12))
      | (1ULL << (bapelParser::IF - 12))
      | (1ULL << (bapelParser::FOR - 12))
      | (1ULL << (bapelParser::BREAK - 12))
      | (1ULL << (bapelParser::CONTINUE - 12))
      | (1ULL << (bapelParser::MINUS - 12))
      | (1ULL << (bapelParser::MUL - 12))
      | (1ULL << (bapelParser::NOT - 12))
      | (1ULL << (bapelParser::AMP - 12))
      | (1ULL << (bapelParser::LBRACE - 12))
      | (1ULL << (bapelParser::LPAREN - 12))
      | (1ULL << (bapelParser::IDENTIFIER - 12))
      | (1ULL << (bapelParser::INT_LITERAL - 12))
      | (1ULL << (bapelParser::FLOAT_LITERAL - 12))
      | (1ULL << (bapelParser::RUNE_LITERAL - 12))
      | (1ULL << (bapelParser::STRING_LITERAL - 12)))) != 0)) {
      setState(1030);
      expression();
      setState(1035);
      _errHandler->sync(this);
      _la = _input->LA(1);
      while (_la == bapelParser::COMMA) {
        setState(1031);
        match(bapelParser::COMMA);
        setState(1032);
        expression();
        setState(1037);
        _errHandler->sync(this);
        _la = _input->LA(1);
      }
    }
    setState(1040);
    match(bapelParser::RPAREN);
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- InjectionExprContext ------------------------------------------------------------------

bapelParser::InjectionExprContext::InjectionExprContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::InjectionExprContext::VARIANT() {
  return getToken(bapelParser::VARIANT, 0);
}

tree::TerminalNode* bapelParser::InjectionExprContext::LBRACE() {
  return getToken(bapelParser::LBRACE, 0);
}

bapelParser::Type_Context* bapelParser::InjectionExprContext::type_() {
  return getRuleContext<bapelParser::Type_Context>(0);
}

bapelParser::LabelValueContext* bapelParser::InjectionExprContext::labelValue() {
  return getRuleContext<bapelParser::LabelValueContext>(0);
}

tree::TerminalNode* bapelParser::InjectionExprContext::RBRACE() {
  return getToken(bapelParser::RBRACE, 0);
}


size_t bapelParser::InjectionExprContext::getRuleIndex() const {
  return bapelParser::RuleInjectionExpr;
}


antlrcpp::Any bapelParser::InjectionExprContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitInjectionExpr(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::InjectionExprContext* bapelParser::injectionExpr() {
  InjectionExprContext *_localctx = _tracker.createInstance<InjectionExprContext>(_ctx, getState());
  enterRule(_localctx, 174, bapelParser::RuleInjectionExpr);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(1042);
    match(bapelParser::VARIANT);
    setState(1043);
    match(bapelParser::LBRACE);
    setState(1044);
    type_();
    setState(1045);
    labelValue();
    setState(1046);
    match(bapelParser::RBRACE);
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- StructExprContext ------------------------------------------------------------------

bapelParser::StructExprContext::StructExprContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::StructExprContext::STRUCT() {
  return getToken(bapelParser::STRUCT, 0);
}

tree::TerminalNode* bapelParser::StructExprContext::LBRACE() {
  return getToken(bapelParser::LBRACE, 0);
}

tree::TerminalNode* bapelParser::StructExprContext::RBRACE() {
  return getToken(bapelParser::RBRACE, 0);
}

bapelParser::Type_Context* bapelParser::StructExprContext::type_() {
  return getRuleContext<bapelParser::Type_Context>(0);
}

bapelParser::LabelValuesContext* bapelParser::StructExprContext::labelValues() {
  return getRuleContext<bapelParser::LabelValuesContext>(0);
}

tree::TerminalNode* bapelParser::StructExprContext::COMMA() {
  return getToken(bapelParser::COMMA, 0);
}


size_t bapelParser::StructExprContext::getRuleIndex() const {
  return bapelParser::RuleStructExpr;
}


antlrcpp::Any bapelParser::StructExprContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitStructExpr(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::StructExprContext* bapelParser::structExpr() {
  StructExprContext *_localctx = _tracker.createInstance<StructExprContext>(_ctx, getState());
  enterRule(_localctx, 176, bapelParser::RuleStructExpr);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(1048);
    match(bapelParser::STRUCT);
    setState(1050);
    _errHandler->sync(this);

    _la = _input->LA(1);
    if (((((_la - 14) & ~ 0x3fULL) == 0) &&
      ((1ULL << (_la - 14)) & ((1ULL << (bapelParser::FORALL - 14))
      | (1ULL << (bapelParser::STRUCT - 14))
      | (1ULL << (bapelParser::VARIANT - 14))
      | (1ULL << (bapelParser::AMP - 14))
      | (1ULL << (bapelParser::LPAREN - 14))
      | (1ULL << (bapelParser::LBRACKET - 14))
      | (1ULL << (bapelParser::SINGLE_QUOTE - 14))
      | (1ULL << (bapelParser::IDENTIFIER - 14)))) != 0)) {
      setState(1049);
      type_();
    }
    setState(1052);
    match(bapelParser::LBRACE);
    setState(1057);
    _errHandler->sync(this);

    _la = _input->LA(1);
    if (((((_la - 58) & ~ 0x3fULL) == 0) &&
      ((1ULL << (_la - 58)) & ((1ULL << (bapelParser::LPAREN - 58))
      | (1ULL << (bapelParser::IDENTIFIER - 58))
      | (1ULL << (bapelParser::INT_LITERAL - 58)))) != 0)) {
      setState(1053);
      labelValues();

      setState(1055);
      _errHandler->sync(this);

      _la = _input->LA(1);
      if (_la == bapelParser::COMMA) {
        setState(1054);
        match(bapelParser::COMMA);
      }
    }
    setState(1059);
    match(bapelParser::RBRACE);
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- LabelValuesContext ------------------------------------------------------------------

bapelParser::LabelValuesContext::LabelValuesContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

std::vector<bapelParser::LabelValueContext *> bapelParser::LabelValuesContext::labelValue() {
  return getRuleContexts<bapelParser::LabelValueContext>();
}

bapelParser::LabelValueContext* bapelParser::LabelValuesContext::labelValue(size_t i) {
  return getRuleContext<bapelParser::LabelValueContext>(i);
}

std::vector<tree::TerminalNode *> bapelParser::LabelValuesContext::COMMA() {
  return getTokens(bapelParser::COMMA);
}

tree::TerminalNode* bapelParser::LabelValuesContext::COMMA(size_t i) {
  return getToken(bapelParser::COMMA, i);
}


size_t bapelParser::LabelValuesContext::getRuleIndex() const {
  return bapelParser::RuleLabelValues;
}


antlrcpp::Any bapelParser::LabelValuesContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitLabelValues(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::LabelValuesContext* bapelParser::labelValues() {
  LabelValuesContext *_localctx = _tracker.createInstance<LabelValuesContext>(_ctx, getState());
  enterRule(_localctx, 178, bapelParser::RuleLabelValues);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    size_t alt;
    enterOuterAlt(_localctx, 1);
    setState(1061);
    labelValue();
    setState(1066);
    _errHandler->sync(this);
    alt = getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 129, _ctx);
    while (alt != 2 && alt != atn::ATN::INVALID_ALT_NUMBER) {
      if (alt == 1) {
        setState(1062);
        match(bapelParser::COMMA);
        setState(1063);
        labelValue(); 
      }
      setState(1068);
      _errHandler->sync(this);
      alt = getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 129, _ctx);
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- LabelValueContext ------------------------------------------------------------------

bapelParser::LabelValueContext::LabelValueContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

bapelParser::IdContext* bapelParser::LabelValueContext::id() {
  return getRuleContext<bapelParser::IdContext>(0);
}

tree::TerminalNode* bapelParser::LabelValueContext::ASSIGN() {
  return getToken(bapelParser::ASSIGN, 0);
}

bapelParser::ExpressionContext* bapelParser::LabelValueContext::expression() {
  return getRuleContext<bapelParser::ExpressionContext>(0);
}

tree::TerminalNode* bapelParser::LabelValueContext::INT_LITERAL() {
  return getToken(bapelParser::INT_LITERAL, 0);
}


size_t bapelParser::LabelValueContext::getRuleIndex() const {
  return bapelParser::RuleLabelValue;
}


antlrcpp::Any bapelParser::LabelValueContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitLabelValue(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::LabelValueContext* bapelParser::labelValue() {
  LabelValueContext *_localctx = _tracker.createInstance<LabelValueContext>(_ctx, getState());
  enterRule(_localctx, 180, bapelParser::RuleLabelValue);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    setState(1076);
    _errHandler->sync(this);
    switch (_input->LA(1)) {
      case bapelParser::LPAREN:
      case bapelParser::IDENTIFIER: {
        enterOuterAlt(_localctx, 1);
        setState(1069);
        id();
        setState(1070);
        match(bapelParser::ASSIGN);
        setState(1071);
        expression();
        break;
      }

      case bapelParser::INT_LITERAL: {
        enterOuterAlt(_localctx, 2);
        setState(1073);
        match(bapelParser::INT_LITERAL);
        setState(1074);
        match(bapelParser::ASSIGN);
        setState(1075);
        expression();
        break;
      }

    default:
      throw NoViableAltException(this);
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- TupleExprContext ------------------------------------------------------------------

bapelParser::TupleExprContext::TupleExprContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

tree::TerminalNode* bapelParser::TupleExprContext::LPAREN() {
  return getToken(bapelParser::LPAREN, 0);
}

tree::TerminalNode* bapelParser::TupleExprContext::RPAREN() {
  return getToken(bapelParser::RPAREN, 0);
}

bapelParser::TupleExprArgsContext* bapelParser::TupleExprContext::tupleExprArgs() {
  return getRuleContext<bapelParser::TupleExprArgsContext>(0);
}


size_t bapelParser::TupleExprContext::getRuleIndex() const {
  return bapelParser::RuleTupleExpr;
}


antlrcpp::Any bapelParser::TupleExprContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitTupleExpr(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::TupleExprContext* bapelParser::tupleExpr() {
  TupleExprContext *_localctx = _tracker.createInstance<TupleExprContext>(_ctx, getState());
  enterRule(_localctx, 182, bapelParser::RuleTupleExpr);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    setState(1084);
    _errHandler->sync(this);
    switch (getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 131, _ctx)) {
    case 1: {
      enterOuterAlt(_localctx, 1);
      setState(1078);
      match(bapelParser::LPAREN);
      setState(1079);
      match(bapelParser::RPAREN);
      break;
    }

    case 2: {
      enterOuterAlt(_localctx, 2);
      setState(1080);
      match(bapelParser::LPAREN);
      setState(1081);
      tupleExprArgs();
      setState(1082);
      match(bapelParser::RPAREN);
      break;
    }

    default:
      break;
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- TupleExprArgsContext ------------------------------------------------------------------

bapelParser::TupleExprArgsContext::TupleExprArgsContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

std::vector<bapelParser::ExpressionContext *> bapelParser::TupleExprArgsContext::expression() {
  return getRuleContexts<bapelParser::ExpressionContext>();
}

bapelParser::ExpressionContext* bapelParser::TupleExprArgsContext::expression(size_t i) {
  return getRuleContext<bapelParser::ExpressionContext>(i);
}

std::vector<tree::TerminalNode *> bapelParser::TupleExprArgsContext::COMMA() {
  return getTokens(bapelParser::COMMA);
}

tree::TerminalNode* bapelParser::TupleExprArgsContext::COMMA(size_t i) {
  return getToken(bapelParser::COMMA, i);
}


size_t bapelParser::TupleExprArgsContext::getRuleIndex() const {
  return bapelParser::RuleTupleExprArgs;
}


antlrcpp::Any bapelParser::TupleExprArgsContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitTupleExprArgs(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::TupleExprArgsContext* bapelParser::tupleExprArgs() {
  TupleExprArgsContext *_localctx = _tracker.createInstance<TupleExprArgsContext>(_ctx, getState());
  enterRule(_localctx, 184, bapelParser::RuleTupleExprArgs);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(1086);
    expression();
    setState(1089); 
    _errHandler->sync(this);
    _la = _input->LA(1);
    do {
      setState(1087);
      match(bapelParser::COMMA);
      setState(1088);
      expression();
      setState(1091); 
      _errHandler->sync(this);
      _la = _input->LA(1);
    } while (_la == bapelParser::COMMA);
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- VarExprContext ------------------------------------------------------------------

bapelParser::VarExprContext::VarExprContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

bapelParser::IdContext* bapelParser::VarExprContext::id() {
  return getRuleContext<bapelParser::IdContext>(0);
}


size_t bapelParser::VarExprContext::getRuleIndex() const {
  return bapelParser::RuleVarExpr;
}


antlrcpp::Any bapelParser::VarExprContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitVarExpr(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::VarExprContext* bapelParser::varExpr() {
  VarExprContext *_localctx = _tracker.createInstance<VarExprContext>(_ctx, getState());
  enterRule(_localctx, 186, bapelParser::RuleVarExpr);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    enterOuterAlt(_localctx, 1);
    setState(1093);
    id();
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- IdContext ------------------------------------------------------------------

bapelParser::IdContext::IdContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

bapelParser::IdTokensContext* bapelParser::IdContext::idTokens() {
  return getRuleContext<bapelParser::IdTokensContext>(0);
}

tree::TerminalNode* bapelParser::IdContext::LPAREN() {
  return getToken(bapelParser::LPAREN, 0);
}

tree::TerminalNode* bapelParser::IdContext::RPAREN() {
  return getToken(bapelParser::RPAREN, 0);
}

tree::TerminalNode* bapelParser::IdContext::OR() {
  return getToken(bapelParser::OR, 0);
}

tree::TerminalNode* bapelParser::IdContext::AND() {
  return getToken(bapelParser::AND, 0);
}

tree::TerminalNode* bapelParser::IdContext::NE() {
  return getToken(bapelParser::NE, 0);
}

tree::TerminalNode* bapelParser::IdContext::EQ() {
  return getToken(bapelParser::EQ, 0);
}

tree::TerminalNode* bapelParser::IdContext::GT() {
  return getToken(bapelParser::GT, 0);
}

tree::TerminalNode* bapelParser::IdContext::GE() {
  return getToken(bapelParser::GE, 0);
}

tree::TerminalNode* bapelParser::IdContext::LT() {
  return getToken(bapelParser::LT, 0);
}

tree::TerminalNode* bapelParser::IdContext::LE() {
  return getToken(bapelParser::LE, 0);
}

tree::TerminalNode* bapelParser::IdContext::PLUS() {
  return getToken(bapelParser::PLUS, 0);
}

tree::TerminalNode* bapelParser::IdContext::MINUS() {
  return getToken(bapelParser::MINUS, 0);
}

tree::TerminalNode* bapelParser::IdContext::MUL() {
  return getToken(bapelParser::MUL, 0);
}

tree::TerminalNode* bapelParser::IdContext::DIV() {
  return getToken(bapelParser::DIV, 0);
}

tree::TerminalNode* bapelParser::IdContext::MOD() {
  return getToken(bapelParser::MOD, 0);
}

tree::TerminalNode* bapelParser::IdContext::NOT() {
  return getToken(bapelParser::NOT, 0);
}


size_t bapelParser::IdContext::getRuleIndex() const {
  return bapelParser::RuleId;
}


antlrcpp::Any bapelParser::IdContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitId(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::IdContext* bapelParser::id() {
  IdContext *_localctx = _tracker.createInstance<IdContext>(_ctx, getState());
  enterRule(_localctx, 188, bapelParser::RuleId);
  size_t _la = 0;

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    setState(1099);
    _errHandler->sync(this);
    switch (_input->LA(1)) {
      case bapelParser::IDENTIFIER: {
        enterOuterAlt(_localctx, 1);
        setState(1095);
        idTokens();
        break;
      }

      case bapelParser::LPAREN: {
        enterOuterAlt(_localctx, 2);
        setState(1096);
        match(bapelParser::LPAREN);
        setState(1097);
        _la = _input->LA(1);
        if (!((((_la & ~ 0x3fULL) == 0) &&
          ((1ULL << _la) & ((1ULL << bapelParser::OR)
          | (1ULL << bapelParser::AND)
          | (1ULL << bapelParser::NE)
          | (1ULL << bapelParser::EQ)
          | (1ULL << bapelParser::GE)
          | (1ULL << bapelParser::LE)
          | (1ULL << bapelParser::GT)
          | (1ULL << bapelParser::LT)
          | (1ULL << bapelParser::PLUS)
          | (1ULL << bapelParser::MINUS)
          | (1ULL << bapelParser::MUL)
          | (1ULL << bapelParser::DIV)
          | (1ULL << bapelParser::MOD)
          | (1ULL << bapelParser::NOT))) != 0))) {
        _errHandler->recoverInline(this);
        }
        else {
          _errHandler->reportMatch(this);
          consume();
        }
        setState(1098);
        match(bapelParser::RPAREN);
        break;
      }

    default:
      throw NoViableAltException(this);
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

//----------------- IdTokensContext ------------------------------------------------------------------

bapelParser::IdTokensContext::IdTokensContext(ParserRuleContext *parent, size_t invokingState)
  : ParserRuleContext(parent, invokingState) {
}

std::vector<tree::TerminalNode *> bapelParser::IdTokensContext::IDENTIFIER() {
  return getTokens(bapelParser::IDENTIFIER);
}

tree::TerminalNode* bapelParser::IdTokensContext::IDENTIFIER(size_t i) {
  return getToken(bapelParser::IDENTIFIER, i);
}

std::vector<tree::TerminalNode *> bapelParser::IdTokensContext::DOUBLE_COLON() {
  return getTokens(bapelParser::DOUBLE_COLON);
}

tree::TerminalNode* bapelParser::IdTokensContext::DOUBLE_COLON(size_t i) {
  return getToken(bapelParser::DOUBLE_COLON, i);
}


size_t bapelParser::IdTokensContext::getRuleIndex() const {
  return bapelParser::RuleIdTokens;
}


antlrcpp::Any bapelParser::IdTokensContext::accept(tree::ParseTreeVisitor *visitor) {
  if (auto parserVisitor = dynamic_cast<bapelVisitor*>(visitor))
    return parserVisitor->visitIdTokens(this);
  else
    return visitor->visitChildren(this);
}

bapelParser::IdTokensContext* bapelParser::idTokens() {
  IdTokensContext *_localctx = _tracker.createInstance<IdTokensContext>(_ctx, getState());
  enterRule(_localctx, 190, bapelParser::RuleIdTokens);

#if __cplusplus > 201703L
  auto onExit = finally([=, this] {
#else
  auto onExit = finally([=] {
#endif
    exitRule();
  });
  try {
    size_t alt;
    enterOuterAlt(_localctx, 1);
    setState(1101);
    match(bapelParser::IDENTIFIER);
    setState(1106);
    _errHandler->sync(this);
    alt = getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 134, _ctx);
    while (alt != 2 && alt != atn::ATN::INVALID_ALT_NUMBER) {
      if (alt == 1) {
        setState(1102);
        match(bapelParser::DOUBLE_COLON);
        setState(1103);
        match(bapelParser::IDENTIFIER); 
      }
      setState(1108);
      _errHandler->sync(this);
      alt = getInterpreter<atn::ParserATNSimulator>()->adaptivePredict(_input, 134, _ctx);
    }
   
  }
  catch (RecognitionException &e) {
    _errHandler->reportError(this, e);
    _localctx->exception = std::current_exception();
    _errHandler->recover(this, _localctx->exception);
  }

  return _localctx;
}

bool bapelParser::sempred(RuleContext *context, size_t ruleIndex, size_t predicateIndex) {
  switch (ruleIndex) {
    case 38: return appTypeSempred(dynamic_cast<AppTypeContext *>(context), predicateIndex);
    case 78: return operatorExprSempred(dynamic_cast<OperatorExprContext *>(context), predicateIndex);
    case 79: return applicativeExprSempred(dynamic_cast<ApplicativeExprContext *>(context), predicateIndex);
    case 84: return projectionExprSempred(dynamic_cast<ProjectionExprContext *>(context), predicateIndex);

  default:
    break;
  }
  return true;
}

bool bapelParser::appTypeSempred(AppTypeContext *_localctx, size_t predicateIndex) {
  switch (predicateIndex) {
    case 0: return precpred(_ctx, 2);

  default:
    break;
  }
  return true;
}

bool bapelParser::operatorExprSempred(OperatorExprContext *_localctx, size_t predicateIndex) {
  switch (predicateIndex) {
    case 1: return precpred(_ctx, 7);
    case 2: return precpred(_ctx, 6);
    case 3: return precpred(_ctx, 5);
    case 4: return precpred(_ctx, 4);
    case 5: return precpred(_ctx, 2);
    case 6: return precpred(_ctx, 1);
    case 7: return precpred(_ctx, 3);

  default:
    break;
  }
  return true;
}

bool bapelParser::applicativeExprSempred(ApplicativeExprContext *_localctx, size_t predicateIndex) {
  switch (predicateIndex) {
    case 8: return precpred(_ctx, 3);
    case 9: return precpred(_ctx, 2);

  default:
    break;
  }
  return true;
}

bool bapelParser::projectionExprSempred(ProjectionExprContext *_localctx, size_t predicateIndex) {
  switch (predicateIndex) {
    case 10: return precpred(_ctx, 3);
    case 11: return precpred(_ctx, 2);

  default:
    break;
  }
  return true;
}

// Static vars and initialization.
std::vector<dfa::DFA> bapelParser::_decisionToDFA;
atn::PredictionContextCache bapelParser::_sharedContextCache;

// We own the ATN which in turn owns the ATN states.
atn::ATN bapelParser::_atn;
std::vector<uint16_t> bapelParser::_serializedATN;

std::vector<std::string> bapelParser::_ruleNames = {
  "sourceFile", "moduleHeader", "implementsHeader", "workspace", "packagesSection", 
  "packageRule", "importsSection", "implsSection", "flagsSection", "moduleID", 
  "filename", "sources", "source", "externBlock", "externItem", "externImplBlock", 
  "externMethod", "scopeBlock", "traitDecl", "traitMethod", "implBlock", 
  "declNoExport", "functionNoExport", "functionArgs", "arg", "decl", "unexportedDecl", 
  "declNoTerm", "termDecl", "typeDecl", "typeAbstraction", "boundedTvar", 
  "tvar", "traitBound", "type_", "forallType", "functionType", "ptrType", 
  "appType", "primaryType", "regionPtrType", "arrayType", "structType", 
  "fields", "field", "tupleType", "variantType", "tags", "tag", "expression", 
  "expressionWithoutBlock", "expressionWithBlock", "assignLhs", "assignTerm", 
  "returnTerm", "breakTerm", "continueTerm", "ifTerm", "forTerm", "captureList", 
  "captureItem", "lambdaArg", "lambdaArgs", "lambdaTerm", "matchTerm", "matchArms", 
  "matchArm", "condMatchArms", "condMatchArm", "pattern", "structPatField", 
  "regionTerm", "blockExpr", "blockStatements", "statements", "statement", 
  "letStatement", "expressionStatement", "operatorExpr", "applicativeExpr", 
  "typeApplicativeExpr", "typeApplicativeArgs", "basePrimaryExpr", "primaryExpr", 
  "projectionExpr", "derefExpr", "parenExpr", "injectionExpr", "structExpr", 
  "labelValues", "labelValue", "tupleExpr", "tupleExprArgs", "varExpr", 
  "id", "idTokens"
};

std::vector<std::string> bapelParser::_literalNames = {
  "", "'workspace'", "'packages'", "'prefix'", "'module'", "'implements'", 
  "'imports'", "'impls'", "'flags'", "'in'", "'pub'", "'decl'", "'fn'", 
  "'type'", "'forall'", "'struct'", "'variant'", "'match'", "'is'", "'region'", 
  "'sync'", "'scope'", "'let'", "'return'", "'if'", "'else'", "'for'", "'break'", 
  "'continue'", "'trait'", "'impl'", "'extern'", "'::'", "'->'", "'=>'", 
  "'<-'", "'||'", "'&&'", "'!='", "'=='", "'>='", "'<='", "'>'", "'<'", 
  "'+'", "'-'", "'*'", "'/'", "'%'", "'!'", "'&'", "'.'", "'='", "','", 
  "';'", "':'", "'{'", "'}'", "'('", "')'", "'['", "']'", "'''", "'\u003F'"
};

std::vector<std::string> bapelParser::_symbolicNames = {
  "", "WORKSPACE", "PACKAGES", "PREFIX", "MODULE", "IMPLEMENTS", "IMPORTS", 
  "IMPLS", "FLAGS", "IN", "PUB", "DECL", "FN", "TYPE", "FORALL", "STRUCT", 
  "VARIANT", "MATCH", "IS", "REGION", "SYNC", "SCOPE", "LET", "RETURN", 
  "IF", "ELSE", "FOR", "BREAK", "CONTINUE", "TRAIT", "IMPL", "EXTERN", "DOUBLE_COLON", 
  "ARROW", "FAT_ARROW", "LARROW", "OR", "AND", "NE", "EQ", "GE", "LE", "GT", 
  "LT", "PLUS", "MINUS", "MUL", "DIV", "MOD", "NOT", "AMP", "DOT", "ASSIGN", 
  "COMMA", "SEMI", "COLON", "LBRACE", "RBRACE", "LPAREN", "RPAREN", "LBRACKET", 
  "RBRACKET", "SINGLE_QUOTE", "QUESTION", "IDENTIFIER", "INT_LITERAL", "FLOAT_LITERAL", 
  "RUNE_LITERAL", "STRING_LITERAL", "RAW_STRING_LITERAL", "UNTERMINATED_RUNE_LITERAL", 
  "UNTERMINATED_STRING_LITERAL", "UNTERMINATED_RAW_STRING_LITERAL", "UNTERMINATED_BLOCK_COMMENT", 
  "WS", "LINE_COMMENT", "BLOCK_COMMENT"
};

dfa::Vocabulary bapelParser::_vocabulary(_literalNames, _symbolicNames);

std::vector<std::string> bapelParser::_tokenNames;

bapelParser::Initializer::Initializer() {
	for (size_t i = 0; i < _symbolicNames.size(); ++i) {
		std::string name = _vocabulary.getLiteralName(i);
		if (name.empty()) {
			name = _vocabulary.getSymbolicName(i);
		}

		if (name.empty()) {
			_tokenNames.push_back("<INVALID>");
		} else {
      _tokenNames.push_back(name);
    }
	}

  static const uint16_t serializedATNSegment0[] = {
    0x3, 0x608b, 0xa72a, 0x8133, 0xb9ed, 0x417c, 0x3be7, 0x7786, 0x5964, 
       0x3, 0x4e, 0x458, 0x4, 0x2, 0x9, 0x2, 0x4, 0x3, 0x9, 0x3, 0x4, 0x4, 
       0x9, 0x4, 0x4, 0x5, 0x9, 0x5, 0x4, 0x6, 0x9, 0x6, 0x4, 0x7, 0x9, 
       0x7, 0x4, 0x8, 0x9, 0x8, 0x4, 0x9, 0x9, 0x9, 0x4, 0xa, 0x9, 0xa, 
       0x4, 0xb, 0x9, 0xb, 0x4, 0xc, 0x9, 0xc, 0x4, 0xd, 0x9, 0xd, 0x4, 
       0xe, 0x9, 0xe, 0x4, 0xf, 0x9, 0xf, 0x4, 0x10, 0x9, 0x10, 0x4, 0x11, 
       0x9, 0x11, 0x4, 0x12, 0x9, 0x12, 0x4, 0x13, 0x9, 0x13, 0x4, 0x14, 
       0x9, 0x14, 0x4, 0x15, 0x9, 0x15, 0x4, 0x16, 0x9, 0x16, 0x4, 0x17, 
       0x9, 0x17, 0x4, 0x18, 0x9, 0x18, 0x4, 0x19, 0x9, 0x19, 0x4, 0x1a, 
       0x9, 0x1a, 0x4, 0x1b, 0x9, 0x1b, 0x4, 0x1c, 0x9, 0x1c, 0x4, 0x1d, 
       0x9, 0x1d, 0x4, 0x1e, 0x9, 0x1e, 0x4, 0x1f, 0x9, 0x1f, 0x4, 0x20, 
       0x9, 0x20, 0x4, 0x21, 0x9, 0x21, 0x4, 0x22, 0x9, 0x22, 0x4, 0x23, 
       0x9, 0x23, 0x4, 0x24, 0x9, 0x24, 0x4, 0x25, 0x9, 0x25, 0x4, 0x26, 
       0x9, 0x26, 0x4, 0x27, 0x9, 0x27, 0x4, 0x28, 0x9, 0x28, 0x4, 0x29, 
       0x9, 0x29, 0x4, 0x2a, 0x9, 0x2a, 0x4, 0x2b, 0x9, 0x2b, 0x4, 0x2c, 
       0x9, 0x2c, 0x4, 0x2d, 0x9, 0x2d, 0x4, 0x2e, 0x9, 0x2e, 0x4, 0x2f, 
       0x9, 0x2f, 0x4, 0x30, 0x9, 0x30, 0x4, 0x31, 0x9, 0x31, 0x4, 0x32, 
       0x9, 0x32, 0x4, 0x33, 0x9, 0x33, 0x4, 0x34, 0x9, 0x34, 0x4, 0x35, 
       0x9, 0x35, 0x4, 0x36, 0x9, 0x36, 0x4, 0x37, 0x9, 0x37, 0x4, 0x38, 
       0x9, 0x38, 0x4, 0x39, 0x9, 0x39, 0x4, 0x3a, 0x9, 0x3a, 0x4, 0x3b, 
       0x9, 0x3b, 0x4, 0x3c, 0x9, 0x3c, 0x4, 0x3d, 0x9, 0x3d, 0x4, 0x3e, 
       0x9, 0x3e, 0x4, 0x3f, 0x9, 0x3f, 0x4, 0x40, 0x9, 0x40, 0x4, 0x41, 
       0x9, 0x41, 0x4, 0x42, 0x9, 0x42, 0x4, 0x43, 0x9, 0x43, 0x4, 0x44, 
       0x9, 0x44, 0x4, 0x45, 0x9, 0x45, 0x4, 0x46, 0x9, 0x46, 0x4, 0x47, 
       0x9, 0x47, 0x4, 0x48, 0x9, 0x48, 0x4, 0x49, 0x9, 0x49, 0x4, 0x4a, 
       0x9, 0x4a, 0x4, 0x4b, 0x9, 0x4b, 0x4, 0x4c, 0x9, 0x4c, 0x4, 0x4d, 
       0x9, 0x4d, 0x4, 0x4e, 0x9, 0x4e, 0x4, 0x4f, 0x9, 0x4f, 0x4, 0x50, 
       0x9, 0x50, 0x4, 0x51, 0x9, 0x51, 0x4, 0x52, 0x9, 0x52, 0x4, 0x53, 
       0x9, 0x53, 0x4, 0x54, 0x9, 0x54, 0x4, 0x55, 0x9, 0x55, 0x4, 0x56, 
       0x9, 0x56, 0x4, 0x57, 0x9, 0x57, 0x4, 0x58, 0x9, 0x58, 0x4, 0x59, 
       0x9, 0x59, 0x4, 0x5a, 0x9, 0x5a, 0x4, 0x5b, 0x9, 0x5b, 0x4, 0x5c, 
       0x9, 0x5c, 0x4, 0x5d, 0x9, 0x5d, 0x4, 0x5e, 0x9, 0x5e, 0x4, 0x5f, 
       0x9, 0x5f, 0x4, 0x60, 0x9, 0x60, 0x4, 0x61, 0x9, 0x61, 0x3, 0x2, 
       0x3, 0x2, 0x5, 0x2, 0xc5, 0xa, 0x2, 0x3, 0x2, 0x5, 0x2, 0xc8, 0xa, 
       0x2, 0x3, 0x2, 0x5, 0x2, 0xcb, 0xa, 0x2, 0x3, 0x2, 0x5, 0x2, 0xce, 
       0xa, 0x2, 0x3, 0x2, 0x3, 0x2, 0x3, 0x2, 0x3, 0x2, 0x5, 0x2, 0xd4, 
       0xa, 0x2, 0x3, 0x2, 0x5, 0x2, 0xd7, 0xa, 0x2, 0x3, 0x2, 0x5, 0x2, 
       0xda, 0xa, 0x2, 0x3, 0x2, 0x5, 0x2, 0xdd, 0xa, 0x2, 0x3, 0x2, 0x3, 
       0x2, 0x5, 0x2, 0xe1, 0xa, 0x2, 0x3, 0x3, 0x5, 0x3, 0xe4, 0xa, 0x3, 
       0x3, 0x3, 0x3, 0x3, 0x3, 0x3, 0x3, 0x4, 0x3, 0x4, 0x3, 0x4, 0x3, 
       0x5, 0x3, 0x5, 0x3, 0x5, 0x3, 0x5, 0x3, 0x5, 0x3, 0x6, 0x3, 0x6, 
       0x3, 0x6, 0x6, 0x6, 0xf4, 0xa, 0x6, 0xd, 0x6, 0xe, 0x6, 0xf5, 0x3, 
       0x6, 0x3, 0x6, 0x3, 0x7, 0x3, 0x7, 0x3, 0x7, 0x3, 0x7, 0x3, 0x7, 
       0x3, 0x7, 0x3, 0x7, 0x3, 0x7, 0x3, 0x7, 0x3, 0x7, 0x5, 0x7, 0x104, 
       0xa, 0x7, 0x3, 0x8, 0x3, 0x8, 0x3, 0x8, 0x6, 0x8, 0x109, 0xa, 0x8, 
       0xd, 0x8, 0xe, 0x8, 0x10a, 0x3, 0x8, 0x3, 0x8, 0x3, 0x9, 0x3, 0x9, 
       0x3, 0x9, 0x6, 0x9, 0x112, 0xa, 0x9, 0xd, 0x9, 0xe, 0x9, 0x113, 0x3, 
       0x9, 0x3, 0x9, 0x3, 0xa, 0x3, 0xa, 0x3, 0xa, 0x6, 0xa, 0x11b, 0xa, 
       0xa, 0xd, 0xa, 0xe, 0xa, 0x11c, 0x3, 0xa, 0x3, 0xa, 0x3, 0xb, 0x3, 
       0xb, 0x3, 0xb, 0x7, 0xb, 0x124, 0xa, 0xb, 0xc, 0xb, 0xe, 0xb, 0x127, 
       0xb, 0xb, 0x3, 0xc, 0x3, 0xc, 0x3, 0xd, 0x6, 0xd, 0x12c, 0xa, 0xd, 
       0xd, 0xd, 0xe, 0xd, 0x12d, 0x3, 0xe, 0x3, 0xe, 0x3, 0xe, 0x3, 0xe, 
       0x3, 0xe, 0x3, 0xe, 0x3, 0xe, 0x3, 0xe, 0x3, 0xe, 0x3, 0xe, 0x5, 
       0xe, 0x13a, 0xa, 0xe, 0x3, 0xf, 0x3, 0xf, 0x3, 0xf, 0x7, 0xf, 0x13f, 
       0xa, 0xf, 0xc, 0xf, 0xe, 0xf, 0x142, 0xb, 0xf, 0x3, 0xf, 0x3, 0xf, 
       0x3, 0x10, 0x3, 0x10, 0x5, 0x10, 0x148, 0xa, 0x10, 0x3, 0x10, 0x3, 
       0x10, 0x3, 0x10, 0x5, 0x10, 0x14d, 0xa, 0x10, 0x3, 0x10, 0x3, 0x10, 
       0x3, 0x10, 0x3, 0x10, 0x3, 0x10, 0x3, 0x10, 0x3, 0x10, 0x3, 0x10, 
       0x5, 0x10, 0x157, 0xa, 0x10, 0x3, 0x11, 0x3, 0x11, 0x5, 0x11, 0x15b, 
       0xa, 0x11, 0x3, 0x11, 0x3, 0x11, 0x3, 0x11, 0x3, 0x11, 0x3, 0x11, 
       0x7, 0x11, 0x162, 0xa, 0x11, 0xc, 0x11, 0xe, 0x11, 0x165, 0xb, 0x11, 
       0x3, 0x11, 0x3, 0x11, 0x3, 0x11, 0x3, 0x11, 0x5, 0x11, 0x16b, 0xa, 
       0x11, 0x3, 0x11, 0x3, 0x11, 0x3, 0x11, 0x7, 0x11, 0x170, 0xa, 0x11, 
       0xc, 0x11, 0xe, 0x11, 0x173, 0xb, 0x11, 0x3, 0x11, 0x3, 0x11, 0x5, 
       0x11, 0x177, 0xa, 0x11, 0x3, 0x12, 0x3, 0x12, 0x3, 0x12, 0x5, 0x12, 
       0x17c, 0xa, 0x12, 0x3, 0x12, 0x3, 0x12, 0x3, 0x12, 0x3, 0x12, 0x3, 
       0x13, 0x3, 0x13, 0x3, 0x13, 0x5, 0x13, 0x185, 0xa, 0x13, 0x3, 0x13, 
       0x3, 0x13, 0x7, 0x13, 0x189, 0xa, 0x13, 0xc, 0x13, 0xe, 0x13, 0x18c, 
       0xb, 0x13, 0x3, 0x13, 0x3, 0x13, 0x3, 0x14, 0x3, 0x14, 0x3, 0x14, 
       0x5, 0x14, 0x193, 0xa, 0x14, 0x3, 0x14, 0x3, 0x14, 0x7, 0x14, 0x197, 
       0xa, 0x14, 0xc, 0x14, 0xe, 0x14, 0x19a, 0xb, 0x14, 0x3, 0x14, 0x3, 
       0x14, 0x3, 0x15, 0x3, 0x15, 0x3, 0x15, 0x5, 0x15, 0x1a1, 0xa, 0x15, 
       0x3, 0x15, 0x3, 0x15, 0x3, 0x15, 0x3, 0x15, 0x3, 0x16, 0x3, 0x16, 
       0x5, 0x16, 0x1a9, 0xa, 0x16, 0x3, 0x16, 0x3, 0x16, 0x3, 0x16, 0x3, 
       0x16, 0x3, 0x16, 0x7, 0x16, 0x1b0, 0xa, 0x16, 0xc, 0x16, 0xe, 0x16, 
       0x1b3, 0xb, 0x16, 0x3, 0x16, 0x3, 0x16, 0x3, 0x16, 0x3, 0x16, 0x5, 
       0x16, 0x1b9, 0xa, 0x16, 0x3, 0x16, 0x3, 0x16, 0x3, 0x16, 0x7, 0x16, 
       0x1be, 0xa, 0x16, 0xc, 0x16, 0xe, 0x16, 0x1c1, 0xb, 0x16, 0x3, 0x16, 
       0x3, 0x16, 0x5, 0x16, 0x1c5, 0xa, 0x16, 0x3, 0x17, 0x3, 0x17, 0x3, 
       0x17, 0x3, 0x17, 0x3, 0x17, 0x5, 0x17, 0x1cc, 0xa, 0x17, 0x3, 0x18, 
       0x3, 0x18, 0x3, 0x18, 0x5, 0x18, 0x1d1, 0xa, 0x18, 0x3, 0x18, 0x3, 
       0x18, 0x3, 0x18, 0x3, 0x18, 0x3, 0x18, 0x3, 0x19, 0x3, 0x19, 0x3, 
       0x19, 0x3, 0x19, 0x7, 0x19, 0x1dc, 0xa, 0x19, 0xc, 0x19, 0xe, 0x19, 
       0x1df, 0xb, 0x19, 0x5, 0x19, 0x1e1, 0xa, 0x19, 0x3, 0x19, 0x3, 0x19, 
       0x3, 0x1a, 0x3, 0x1a, 0x3, 0x1a, 0x3, 0x1a, 0x3, 0x1b, 0x3, 0x1b, 
       0x3, 0x1b, 0x5, 0x1b, 0x1ec, 0xa, 0x1b, 0x3, 0x1c, 0x3, 0x1c, 0x5, 
       0x1c, 0x1f0, 0xa, 0x1c, 0x3, 0x1d, 0x3, 0x1d, 0x3, 0x1d, 0x5, 0x1d, 
       0x1f5, 0xa, 0x1d, 0x3, 0x1e, 0x3, 0x1e, 0x3, 0x1e, 0x3, 0x1e, 0x3, 
       0x1f, 0x3, 0x1f, 0x3, 0x1f, 0x5, 0x1f, 0x1fe, 0xa, 0x1f, 0x3, 0x1f, 
       0x3, 0x1f, 0x5, 0x1f, 0x202, 0xa, 0x1f, 0x3, 0x20, 0x3, 0x20, 0x3, 
       0x20, 0x3, 0x20, 0x7, 0x20, 0x208, 0xa, 0x20, 0xc, 0x20, 0xe, 0x20, 
       0x20b, 0xb, 0x20, 0x3, 0x20, 0x3, 0x20, 0x3, 0x21, 0x3, 0x21, 0x3, 
       0x21, 0x5, 0x21, 0x212, 0xa, 0x21, 0x3, 0x22, 0x3, 0x22, 0x3, 0x22, 
       0x3, 0x23, 0x3, 0x23, 0x3, 0x23, 0x7, 0x23, 0x21a, 0xa, 0x23, 0xc, 
       0x23, 0xe, 0x23, 0x21d, 0xb, 0x23, 0x3, 0x24, 0x3, 0x24, 0x3, 0x25, 
       0x3, 0x25, 0x3, 0x25, 0x3, 0x25, 0x3, 0x25, 0x5, 0x25, 0x226, 0xa, 
       0x25, 0x3, 0x26, 0x3, 0x26, 0x3, 0x26, 0x5, 0x26, 0x22b, 0xa, 0x26, 
       0x3, 0x27, 0x3, 0x27, 0x3, 0x27, 0x5, 0x27, 0x230, 0xa, 0x27, 0x3, 
       0x28, 0x3, 0x28, 0x3, 0x28, 0x3, 0x28, 0x3, 0x28, 0x7, 0x28, 0x237, 
       0xa, 0x28, 0xc, 0x28, 0xe, 0x28, 0x23a, 0xb, 0x28, 0x3, 0x29, 0x3, 
       0x29, 0x3, 0x29, 0x3, 0x29, 0x3, 0x29, 0x3, 0x29, 0x3, 0x29, 0x3, 
       0x29, 0x5, 0x29, 0x244, 0xa, 0x29, 0x3, 0x2a, 0x3, 0x2a, 0x3, 0x2a, 
       0x5, 0x2a, 0x249, 0xa, 0x2a, 0x3, 0x2a, 0x3, 0x2a, 0x3, 0x2a, 0x3, 
       0x2b, 0x3, 0x2b, 0x3, 0x2b, 0x3, 0x2b, 0x5, 0x2b, 0x252, 0xa, 0x2b, 
       0x3, 0x2b, 0x5, 0x2b, 0x255, 0xa, 0x2b, 0x3, 0x2b, 0x3, 0x2b, 0x3, 
       0x2c, 0x3, 0x2c, 0x3, 0x2c, 0x3, 0x2c, 0x5, 0x2c, 0x25d, 0xa, 0x2c, 
       0x5, 0x2c, 0x25f, 0xa, 0x2c, 0x3, 0x2c, 0x3, 0x2c, 0x3, 0x2d, 0x3, 
       0x2d, 0x3, 0x2d, 0x7, 0x2d, 0x266, 0xa, 0x2d, 0xc, 0x2d, 0xe, 0x2d, 
       0x269, 0xb, 0x2d, 0x3, 0x2e, 0x3, 0x2e, 0x3, 0x2e, 0x3, 0x2e, 0x3, 
       0x2f, 0x3, 0x2f, 0x3, 0x2f, 0x3, 0x2f, 0x7, 0x2f, 0x273, 0xa, 0x2f, 
       0xc, 0x2f, 0xe, 0x2f, 0x276, 0xb, 0x2f, 0x5, 0x2f, 0x278, 0xa, 0x2f, 
       0x3, 0x2f, 0x3, 0x2f, 0x3, 0x30, 0x3, 0x30, 0x3, 0x30, 0x3, 0x30, 
       0x5, 0x30, 0x280, 0xa, 0x30, 0x5, 0x30, 0x282, 0xa, 0x30, 0x3, 0x30, 
       0x3, 0x30, 0x3, 0x31, 0x3, 0x31, 0x3, 0x31, 0x7, 0x31, 0x289, 0xa, 
       0x31, 0xc, 0x31, 0xe, 0x31, 0x28c, 0xb, 0x31, 0x3, 0x32, 0x3, 0x32, 
       0x5, 0x32, 0x290, 0xa, 0x32, 0x3, 0x33, 0x3, 0x33, 0x5, 0x33, 0x294, 
       0xa, 0x33, 0x3, 0x34, 0x3, 0x34, 0x3, 0x34, 0x3, 0x34, 0x3, 0x34, 
       0x5, 0x34, 0x29b, 0xa, 0x34, 0x3, 0x35, 0x3, 0x35, 0x3, 0x35, 0x3, 
       0x35, 0x3, 0x35, 0x3, 0x35, 0x5, 0x35, 0x2a3, 0xa, 0x35, 0x3, 0x36, 
       0x3, 0x36, 0x3, 0x36, 0x7, 0x36, 0x2a8, 0xa, 0x36, 0xc, 0x36, 0xe, 
       0x36, 0x2ab, 0xb, 0x36, 0x3, 0x36, 0x3, 0x36, 0x3, 0x36, 0x3, 0x36, 
       0x3, 0x36, 0x3, 0x36, 0x3, 0x36, 0x3, 0x36, 0x7, 0x36, 0x2b5, 0xa, 
       0x36, 0xc, 0x36, 0xe, 0x36, 0x2b8, 0xb, 0x36, 0x3, 0x36, 0x5, 0x36, 
       0x2bb, 0xa, 0x36, 0x3, 0x37, 0x3, 0x37, 0x3, 0x37, 0x3, 0x37, 0x3, 
       0x38, 0x3, 0x38, 0x3, 0x38, 0x3, 0x39, 0x3, 0x39, 0x3, 0x3a, 0x3, 
       0x3a, 0x3, 0x3b, 0x3, 0x3b, 0x3, 0x3b, 0x3, 0x3b, 0x3, 0x3b, 0x3, 
       0x3b, 0x5, 0x3b, 0x2ce, 0xa, 0x3b, 0x5, 0x3b, 0x2d0, 0xa, 0x3b, 0x3, 
       0x3c, 0x3, 0x3c, 0x3, 0x3c, 0x3, 0x3c, 0x3, 0x3c, 0x3, 0x3c, 0x3, 
       0x3c, 0x3, 0x3c, 0x5, 0x3c, 0x2da, 0xa, 0x3c, 0x3, 0x3c, 0x5, 0x3c, 
       0x2dd, 0xa, 0x3c, 0x3, 0x3d, 0x3, 0x3d, 0x3, 0x3d, 0x3, 0x3d, 0x7, 
       0x3d, 0x2e3, 0xa, 0x3d, 0xc, 0x3d, 0xe, 0x3d, 0x2e6, 0xb, 0x3d, 0x3, 
       0x3d, 0x3, 0x3d, 0x3, 0x3e, 0x5, 0x3e, 0x2eb, 0xa, 0x3e, 0x3, 0x3e, 
       0x3, 0x3e, 0x3, 0x3f, 0x3, 0x3f, 0x3, 0x3f, 0x5, 0x3f, 0x2f2, 0xa, 
       0x3f, 0x3, 0x40, 0x3, 0x40, 0x3, 0x40, 0x3, 0x40, 0x7, 0x40, 0x2f8, 
       0xa, 0x40, 0xc, 0x40, 0xe, 0x40, 0x2fb, 0xb, 0x40, 0x5, 0x40, 0x2fd, 
       0xa, 0x40, 0x3, 0x40, 0x3, 0x40, 0x3, 0x41, 0x3, 0x41, 0x5, 0x41, 
       0x303, 0xa, 0x41, 0x3, 0x41, 0x5, 0x41, 0x306, 0xa, 0x41, 0x3, 0x41, 
       0x3, 0x41, 0x3, 0x41, 0x3, 0x42, 0x3, 0x42, 0x3, 0x42, 0x3, 0x42, 
       0x3, 0x42, 0x5, 0x42, 0x310, 0xa, 0x42, 0x3, 0x42, 0x3, 0x42, 0x3, 
       0x42, 0x3, 0x42, 0x3, 0x42, 0x3, 0x42, 0x5, 0x42, 0x318, 0xa, 0x42, 
       0x3, 0x42, 0x3, 0x42, 0x5, 0x42, 0x31c, 0xa, 0x42, 0x3, 0x43, 0x3, 
       0x43, 0x3, 0x43, 0x7, 0x43, 0x321, 0xa, 0x43, 0xc, 0x43, 0xe, 0x43, 
       0x324, 0xb, 0x43, 0x3, 0x44, 0x3, 0x44, 0x5, 0x44, 0x328, 0xa, 0x44, 
       0x3, 0x44, 0x3, 0x44, 0x3, 0x44, 0x3, 0x45, 0x3, 0x45, 0x3, 0x45, 
       0x7, 0x45, 0x330, 0xa, 0x45, 0xc, 0x45, 0xe, 0x45, 0x333, 0xb, 0x45, 
       0x3, 0x46, 0x3, 0x46, 0x3, 0x46, 0x3, 0x46, 0x3, 0x47, 0x5, 0x47, 
       0x33a, 0xa, 0x47, 0x3, 0x47, 0x3, 0x47, 0x3, 0x47, 0x3, 0x47, 0x3, 
       0x47, 0x6, 0x47, 0x341, 0xa, 0x47, 0xd, 0x47, 0xe, 0x47, 0x342, 0x3, 
       0x47, 0x3, 0x47, 0x3, 0x47, 0x3, 0x47, 0x3, 0x47, 0x3, 0x47, 0x7, 
       0x47, 0x34b, 0xa, 0x47, 0xc, 0x47, 0xe, 0x47, 0x34e, 0xb, 0x47, 0x3, 
       0x47, 0x5, 0x47, 0x351, 0xa, 0x47, 0x3, 0x47, 0x3, 0x47, 0x5, 0x47, 
       0x355, 0xa, 0x47, 0x3, 0x48, 0x3, 0x48, 0x3, 0x48, 0x3, 0x48, 0x5, 
       0x48, 0x35b, 0xa, 0x48, 0x3, 0x48, 0x5, 0x48, 0x35e, 0xa, 0x48, 0x3, 
       0x49, 0x3, 0x49, 0x3, 0x49, 0x3, 0x49, 0x3, 0x49, 0x3, 0x49, 0x3, 
       0x49, 0x3, 0x49, 0x3, 0x49, 0x3, 0x49, 0x3, 0x49, 0x5, 0x49, 0x36b, 
       0xa, 0x49, 0x3, 0x49, 0x5, 0x49, 0x36e, 0xa, 0x49, 0x3, 0x4a, 0x3, 
       0x4a, 0x3, 0x4a, 0x3, 0x4a, 0x3, 0x4b, 0x3, 0x4b, 0x5, 0x4b, 0x376, 
       0xa, 0x4b, 0x3, 0x4b, 0x5, 0x4b, 0x379, 0xa, 0x4b, 0x3, 0x4c, 0x6, 
       0x4c, 0x37c, 0xa, 0x4c, 0xd, 0x4c, 0xe, 0x4c, 0x37d, 0x3, 0x4d, 0x3, 
       0x4d, 0x5, 0x4d, 0x382, 0xa, 0x4d, 0x3, 0x4e, 0x3, 0x4e, 0x3, 0x4e, 
       0x3, 0x4e, 0x5, 0x4e, 0x388, 0xa, 0x4e, 0x3, 0x4e, 0x3, 0x4e, 0x3, 
       0x4e, 0x3, 0x4e, 0x3, 0x4f, 0x3, 0x4f, 0x3, 0x4f, 0x3, 0x4f, 0x3, 
       0x4f, 0x5, 0x4f, 0x393, 0xa, 0x4f, 0x5, 0x4f, 0x395, 0xa, 0x4f, 0x3, 
       0x50, 0x3, 0x50, 0x3, 0x50, 0x3, 0x50, 0x5, 0x50, 0x39b, 0xa, 0x50, 
       0x3, 0x50, 0x5, 0x50, 0x39e, 0xa, 0x50, 0x3, 0x50, 0x3, 0x50, 0x3, 
       0x50, 0x5, 0x50, 0x3a3, 0xa, 0x50, 0x3, 0x50, 0x3, 0x50, 0x3, 0x50, 
       0x3, 0x50, 0x5, 0x50, 0x3a9, 0xa, 0x50, 0x3, 0x50, 0x3, 0x50, 0x3, 
       0x50, 0x3, 0x50, 0x5, 0x50, 0x3af, 0xa, 0x50, 0x3, 0x50, 0x3, 0x50, 
       0x3, 0x50, 0x3, 0x50, 0x5, 0x50, 0x3b5, 0xa, 0x50, 0x3, 0x50, 0x3, 
       0x50, 0x3, 0x50, 0x3, 0x50, 0x3, 0x50, 0x3, 0x50, 0x3, 0x50, 0x3, 
       0x50, 0x3, 0x50, 0x3, 0x50, 0x3, 0x50, 0x5, 0x50, 0x3c2, 0xa, 0x50, 
       0x7, 0x50, 0x3c4, 0xa, 0x50, 0xc, 0x50, 0xe, 0x50, 0x3c7, 0xb, 0x50, 
       0x3, 0x51, 0x3, 0x51, 0x3, 0x51, 0x3, 0x51, 0x3, 0x51, 0x3, 0x51, 
       0x3, 0x51, 0x7, 0x51, 0x3d0, 0xa, 0x51, 0xc, 0x51, 0xe, 0x51, 0x3d3, 
       0xb, 0x51, 0x3, 0x52, 0x3, 0x52, 0x3, 0x52, 0x3, 0x52, 0x5, 0x52, 
       0x3d9, 0xa, 0x52, 0x3, 0x53, 0x3, 0x53, 0x3, 0x53, 0x3, 0x53, 0x7, 
       0x53, 0x3df, 0xa, 0x53, 0xc, 0x53, 0xe, 0x53, 0x3e2, 0xb, 0x53, 0x3, 
       0x53, 0x3, 0x53, 0x3, 0x54, 0x3, 0x54, 0x3, 0x54, 0x3, 0x54, 0x3, 
       0x54, 0x5, 0x54, 0x3eb, 0xa, 0x54, 0x3, 0x55, 0x3, 0x55, 0x3, 0x55, 
       0x5, 0x55, 0x3f0, 0xa, 0x55, 0x3, 0x56, 0x3, 0x56, 0x3, 0x56, 0x3, 
       0x56, 0x3, 0x56, 0x3, 0x56, 0x3, 0x56, 0x3, 0x56, 0x3, 0x56, 0x7, 
       0x56, 0x3fb, 0xa, 0x56, 0xc, 0x56, 0xe, 0x56, 0x3fe, 0xb, 0x56, 0x3, 
       0x57, 0x3, 0x57, 0x3, 0x57, 0x3, 0x57, 0x3, 0x57, 0x3, 0x57, 0x5, 
       0x57, 0x406, 0xa, 0x57, 0x3, 0x58, 0x3, 0x58, 0x3, 0x58, 0x3, 0x58, 
       0x7, 0x58, 0x40c, 0xa, 0x58, 0xc, 0x58, 0xe, 0x58, 0x40f, 0xb, 0x58, 
       0x5, 0x58, 0x411, 0xa, 0x58, 0x3, 0x58, 0x3, 0x58, 0x3, 0x59, 0x3, 
       0x59, 0x3, 0x59, 0x3, 0x59, 0x3, 0x59, 0x3, 0x59, 0x3, 0x5a, 0x3, 
       0x5a, 0x5, 0x5a, 0x41d, 0xa, 0x5a, 0x3, 0x5a, 0x3, 0x5a, 0x3, 0x5a, 
       0x5, 0x5a, 0x422, 0xa, 0x5a, 0x5, 0x5a, 0x424, 0xa, 0x5a, 0x3, 0x5a, 
       0x3, 0x5a, 0x3, 0x5b, 0x3, 0x5b, 0x3, 0x5b, 0x7, 0x5b, 0x42b, 0xa, 
       0x5b, 0xc, 0x5b, 0xe, 0x5b, 0x42e, 0xb, 0x5b, 0x3, 0x5c, 0x3, 0x5c, 
       0x3, 0x5c, 0x3, 0x5c, 0x3, 0x5c, 0x3, 0x5c, 0x3, 0x5c, 0x5, 0x5c, 
       0x437, 0xa, 0x5c, 0x3, 0x5d, 0x3, 0x5d, 0x3, 0x5d, 0x3, 0x5d, 0x3, 
       0x5d, 0x3, 0x5d, 0x5, 0x5d, 0x43f, 0xa, 0x5d, 0x3, 0x5e, 0x3, 0x5e, 
       0x3, 0x5e, 0x6, 0x5e, 0x444, 0xa, 0x5e, 0xd, 0x5e, 0xe, 0x5e, 0x445, 
       0x3, 0x5f, 0x3, 0x5f, 0x3, 0x60, 0x3, 0x60, 0x3, 0x60, 0x3, 0x60, 
       0x5, 0x60, 0x44e, 0xa, 0x60, 0x3, 0x61, 0x3, 0x61, 0x3, 0x61, 0x7, 
       0x61, 0x453, 0xa, 0x61, 0xc, 0x61, 0xe, 0x61, 0x456, 0xb, 0x61, 0x3, 
       0x61, 0x2, 0x6, 0x4e, 0x9e, 0xa0, 0xaa, 0x62, 0x2, 0x4, 0x6, 0x8, 
       0xa, 0xc, 0xe, 0x10, 0x12, 0x14, 0x16, 0x18, 0x1a, 0x1c, 0x1e, 0x20, 
       0x22, 0x24, 0x26, 0x28, 0x2a, 0x2c, 0x2e, 0x30, 0x32, 0x34, 0x36, 
       0x38, 0x3a, 0x3c, 0x3e, 0x40, 0x42, 0x44, 0x46, 0x48, 0x4a, 0x4c, 
       0x4e, 0x50, 0x52, 0x54, 0x56, 0x58, 0x5a, 0x5c, 0x5e, 0x60, 0x62, 
       0x64, 0x66, 0x68, 0x6a, 0x6c, 0x6e, 0x70, 0x72, 0x74, 0x76, 0x78, 
       0x7a, 0x7c, 0x7e, 0x80, 0x82, 0x84, 0x86, 0x88, 0x8a, 0x8c, 0x8e, 
       0x90, 0x92, 0x94, 0x96, 0x98, 0x9a, 0x9c, 0x9e, 0xa0, 0xa2, 0xa4, 
       0xa6, 0xa8, 0xaa, 0xac, 0xae, 0xb0, 0xb2, 0xb4, 0xb6, 0xb8, 0xba, 
       0xbc, 0xbe, 0xc0, 0x2, 0xa, 0x4, 0x2, 0x15, 0x16, 0x42, 0x42, 0x3, 
       0x2, 0x42, 0x43, 0x4, 0x2, 0x2f, 0x2f, 0x33, 0x33, 0x3, 0x2, 0x30, 
       0x32, 0x3, 0x2, 0x2e, 0x2f, 0x3, 0x2, 0x2a, 0x2d, 0x3, 0x2, 0x28, 
       0x29, 0x3, 0x2, 0x26, 0x33, 0x2, 0x4a2, 0x2, 0xe0, 0x3, 0x2, 0x2, 
       0x2, 0x4, 0xe3, 0x3, 0x2, 0x2, 0x2, 0x6, 0xe8, 0x3, 0x2, 0x2, 0x2, 
       0x8, 0xeb, 0x3, 0x2, 0x2, 0x2, 0xa, 0xf0, 0x3, 0x2, 0x2, 0x2, 0xc, 
       0x103, 0x3, 0x2, 0x2, 0x2, 0xe, 0x105, 0x3, 0x2, 0x2, 0x2, 0x10, 
       0x10e, 0x3, 0x2, 0x2, 0x2, 0x12, 0x117, 0x3, 0x2, 0x2, 0x2, 0x14, 
       0x120, 0x3, 0x2, 0x2, 0x2, 0x16, 0x128, 0x3, 0x2, 0x2, 0x2, 0x18, 
       0x12b, 0x3, 0x2, 0x2, 0x2, 0x1a, 0x139, 0x3, 0x2, 0x2, 0x2, 0x1c, 
       0x13b, 0x3, 0x2, 0x2, 0x2, 0x1e, 0x156, 0x3, 0x2, 0x2, 0x2, 0x20, 
       0x176, 0x3, 0x2, 0x2, 0x2, 0x22, 0x178, 0x3, 0x2, 0x2, 0x2, 0x24, 
       0x181, 0x3, 0x2, 0x2, 0x2, 0x26, 0x18f, 0x3, 0x2, 0x2, 0x2, 0x28, 
       0x19d, 0x3, 0x2, 0x2, 0x2, 0x2a, 0x1c4, 0x3, 0x2, 0x2, 0x2, 0x2c, 
       0x1cb, 0x3, 0x2, 0x2, 0x2, 0x2e, 0x1cd, 0x3, 0x2, 0x2, 0x2, 0x30, 
       0x1d7, 0x3, 0x2, 0x2, 0x2, 0x32, 0x1e4, 0x3, 0x2, 0x2, 0x2, 0x34, 
       0x1eb, 0x3, 0x2, 0x2, 0x2, 0x36, 0x1ef, 0x3, 0x2, 0x2, 0x2, 0x38, 
       0x1f4, 0x3, 0x2, 0x2, 0x2, 0x3a, 0x1f6, 0x3, 0x2, 0x2, 0x2, 0x3c, 
       0x1fa, 0x3, 0x2, 0x2, 0x2, 0x3e, 0x203, 0x3, 0x2, 0x2, 0x2, 0x40, 
       0x20e, 0x3, 0x2, 0x2, 0x2, 0x42, 0x213, 0x3, 0x2, 0x2, 0x2, 0x44, 
       0x216, 0x3, 0x2, 0x2, 0x2, 0x46, 0x21e, 0x3, 0x2, 0x2, 0x2, 0x48, 
       0x225, 0x3, 0x2, 0x2, 0x2, 0x4a, 0x227, 0x3, 0x2, 0x2, 0x2, 0x4c, 
       0x22f, 0x3, 0x2, 0x2, 0x2, 0x4e, 0x231, 0x3, 0x2, 0x2, 0x2, 0x50, 
       0x243, 0x3, 0x2, 0x2, 0x2, 0x52, 0x248, 0x3, 0x2, 0x2, 0x2, 0x54, 
       0x24d, 0x3, 0x2, 0x2, 0x2, 0x56, 0x258, 0x3, 0x2, 0x2, 0x2, 0x58, 
       0x262, 0x3, 0x2, 0x2, 0x2, 0x5a, 0x26a, 0x3, 0x2, 0x2, 0x2, 0x5c, 
       0x26e, 0x3, 0x2, 0x2, 0x2, 0x5e, 0x27b, 0x3, 0x2, 0x2, 0x2, 0x60, 
       0x285, 0x3, 0x2, 0x2, 0x2, 0x62, 0x28d, 0x3, 0x2, 0x2, 0x2, 0x64, 
       0x293, 0x3, 0x2, 0x2, 0x2, 0x66, 0x29a, 0x3, 0x2, 0x2, 0x2, 0x68, 
       0x2a2, 0x3, 0x2, 0x2, 0x2, 0x6a, 0x2ba, 0x3, 0x2, 0x2, 0x2, 0x6c, 
       0x2bc, 0x3, 0x2, 0x2, 0x2, 0x6e, 0x2c0, 0x3, 0x2, 0x2, 0x2, 0x70, 
       0x2c3, 0x3, 0x2, 0x2, 0x2, 0x72, 0x2c5, 0x3, 0x2, 0x2, 0x2, 0x74, 
       0x2c7, 0x3, 0x2, 0x2, 0x2, 0x76, 0x2dc, 0x3, 0x2, 0x2, 0x2, 0x78, 
       0x2de, 0x3, 0x2, 0x2, 0x2, 0x7a, 0x2ea, 0x3, 0x2, 0x2, 0x2, 0x7c, 
       0x2ee, 0x3, 0x2, 0x2, 0x2, 0x7e, 0x2f3, 0x3, 0x2, 0x2, 0x2, 0x80, 
       0x300, 0x3, 0x2, 0x2, 0x2, 0x82, 0x31b, 0x3, 0x2, 0x2, 0x2, 0x84, 
       0x31d, 0x3, 0x2, 0x2, 0x2, 0x86, 0x325, 0x3, 0x2, 0x2, 0x2, 0x88, 
       0x32c, 0x3, 0x2, 0x2, 0x2, 0x8a, 0x334, 0x3, 0x2, 0x2, 0x2, 0x8c, 
       0x354, 0x3, 0x2, 0x2, 0x2, 0x8e, 0x35d, 0x3, 0x2, 0x2, 0x2, 0x90, 
       0x36d, 0x3, 0x2, 0x2, 0x2, 0x92, 0x36f, 0x3, 0x2, 0x2, 0x2, 0x94, 
       0x378, 0x3, 0x2, 0x2, 0x2, 0x96, 0x37b, 0x3, 0x2, 0x2, 0x2, 0x98, 
       0x381, 0x3, 0x2, 0x2, 0x2, 0x9a, 0x383, 0x3, 0x2, 0x2, 0x2, 0x9c, 
       0x394, 0x3, 0x2, 0x2, 0x2, 0x9e, 0x39d, 0x3, 0x2, 0x2, 0x2, 0xa0, 
       0x3c8, 0x3, 0x2, 0x2, 0x2, 0xa2, 0x3d8, 0x3, 0x2, 0x2, 0x2, 0xa4, 
       0x3da, 0x3, 0x2, 0x2, 0x2, 0xa6, 0x3ea, 0x3, 0x2, 0x2, 0x2, 0xa8, 
       0x3ef, 0x3, 0x2, 0x2, 0x2, 0xaa, 0x3f1, 0x3, 0x2, 0x2, 0x2, 0xac, 
       0x405, 0x3, 0x2, 0x2, 0x2, 0xae, 0x407, 0x3, 0x2, 0x2, 0x2, 0xb0, 
       0x414, 0x3, 0x2, 0x2, 0x2, 0xb2, 0x41a, 0x3, 0x2, 0x2, 0x2, 0xb4, 
       0x427, 0x3, 0x2, 0x2, 0x2, 0xb6, 0x436, 0x3, 0x2, 0x2, 0x2, 0xb8, 
       0x43e, 0x3, 0x2, 0x2, 0x2, 0xba, 0x440, 0x3, 0x2, 0x2, 0x2, 0xbc, 
       0x447, 0x3, 0x2, 0x2, 0x2, 0xbe, 0x44d, 0x3, 0x2, 0x2, 0x2, 0xc0, 
       0x44f, 0x3, 0x2, 0x2, 0x2, 0xc2, 0xc4, 0x5, 0x4, 0x3, 0x2, 0xc3, 
       0xc5, 0x5, 0xe, 0x8, 0x2, 0xc4, 0xc3, 0x3, 0x2, 0x2, 0x2, 0xc4, 0xc5, 
       0x3, 0x2, 0x2, 0x2, 0xc5, 0xc7, 0x3, 0x2, 0x2, 0x2, 0xc6, 0xc8, 0x5, 
       0x10, 0x9, 0x2, 0xc7, 0xc6, 0x3, 0x2, 0x2, 0x2, 0xc7, 0xc8, 0x3, 
       0x2, 0x2, 0x2, 0xc8, 0xca, 0x3, 0x2, 0x2, 0x2, 0xc9, 0xcb, 0x5, 0x12, 
       0xa, 0x2, 0xca, 0xc9, 0x3, 0x2, 0x2, 0x2, 0xca, 0xcb, 0x3, 0x2, 0x2, 
       0x2, 0xcb, 0xcd, 0x3, 0x2, 0x2, 0x2, 0xcc, 0xce, 0x5, 0x18, 0xd, 
       0x2, 0xcd, 0xcc, 0x3, 0x2, 0x2, 0x2, 0xcd, 0xce, 0x3, 0x2, 0x2, 0x2, 
       0xce, 0xcf, 0x3, 0x2, 0x2, 0x2, 0xcf, 0xd0, 0x7, 0x2, 0x2, 0x3, 0xd0, 
       0xe1, 0x3, 0x2, 0x2, 0x2, 0xd1, 0xd3, 0x5, 0x6, 0x4, 0x2, 0xd2, 0xd4, 
       0x5, 0xe, 0x8, 0x2, 0xd3, 0xd2, 0x3, 0x2, 0x2, 0x2, 0xd3, 0xd4, 0x3, 
       0x2, 0x2, 0x2, 0xd4, 0xd6, 0x3, 0x2, 0x2, 0x2, 0xd5, 0xd7, 0x5, 0x10, 
       0x9, 0x2, 0xd6, 0xd5, 0x3, 0x2, 0x2, 0x2, 0xd6, 0xd7, 0x3, 0x2, 0x2, 
       0x2, 0xd7, 0xd9, 0x3, 0x2, 0x2, 0x2, 0xd8, 0xda, 0x5, 0x12, 0xa, 
       0x2, 0xd9, 0xd8, 0x3, 0x2, 0x2, 0x2, 0xd9, 0xda, 0x3, 0x2, 0x2, 0x2, 
       0xda, 0xdc, 0x3, 0x2, 0x2, 0x2, 0xdb, 0xdd, 0x5, 0x18, 0xd, 0x2, 
       0xdc, 0xdb, 0x3, 0x2, 0x2, 0x2, 0xdc, 0xdd, 0x3, 0x2, 0x2, 0x2, 0xdd, 
       0xde, 0x3, 0x2, 0x2, 0x2, 0xde, 0xdf, 0x7, 0x2, 0x2, 0x3, 0xdf, 0xe1, 
       0x3, 0x2, 0x2, 0x2, 0xe0, 0xc2, 0x3, 0x2, 0x2, 0x2, 0xe0, 0xd1, 0x3, 
       0x2, 0x2, 0x2, 0xe1, 0x3, 0x3, 0x2, 0x2, 0x2, 0xe2, 0xe4, 0x7, 0xc, 
       0x2, 0x2, 0xe3, 0xe2, 0x3, 0x2, 0x2, 0x2, 0xe3, 0xe4, 0x3, 0x2, 0x2, 
       0x2, 0xe4, 0xe5, 0x3, 0x2, 0x2, 0x2, 0xe5, 0xe6, 0x7, 0x6, 0x2, 0x2, 
       0xe6, 0xe7, 0x5, 0x14, 0xb, 0x2, 0xe7, 0x5, 0x3, 0x2, 0x2, 0x2, 0xe8, 
       0xe9, 0x7, 0x7, 0x2, 0x2, 0xe9, 0xea, 0x5, 0x14, 0xb, 0x2, 0xea, 
       0x7, 0x3, 0x2, 0x2, 0x2, 0xeb, 0xec, 0x7, 0x3, 0x2, 0x2, 0xec, 0xed, 
       0x7, 0x3a, 0x2, 0x2, 0xed, 0xee, 0x5, 0xa, 0x6, 0x2, 0xee, 0xef, 
       0x7, 0x3b, 0x2, 0x2, 0xef, 0x9, 0x3, 0x2, 0x2, 0x2, 0xf0, 0xf1, 0x7, 
       0x4, 0x2, 0x2, 0xf1, 0xf3, 0x7, 0x3a, 0x2, 0x2, 0xf2, 0xf4, 0x5, 
       0xc, 0x7, 0x2, 0xf3, 0xf2, 0x3, 0x2, 0x2, 0x2, 0xf4, 0xf5, 0x3, 0x2, 
       0x2, 0x2, 0xf5, 0xf3, 0x3, 0x2, 0x2, 0x2, 0xf5, 0xf6, 0x3, 0x2, 0x2, 
       0x2, 0xf6, 0xf7, 0x3, 0x2, 0x2, 0x2, 0xf7, 0xf8, 0x7, 0x3b, 0x2, 
       0x2, 0xf8, 0xb, 0x3, 0x2, 0x2, 0x2, 0xf9, 0xfa, 0x7, 0x5, 0x2, 0x2, 
       0xfa, 0xfb, 0x5, 0x14, 0xb, 0x2, 0xfb, 0xfc, 0x7, 0xb, 0x2, 0x2, 
       0xfc, 0xfd, 0x5, 0x16, 0xc, 0x2, 0xfd, 0x104, 0x3, 0x2, 0x2, 0x2, 
       0xfe, 0xff, 0x7, 0x6, 0x2, 0x2, 0xff, 0x100, 0x5, 0x14, 0xb, 0x2, 
       0x100, 0x101, 0x7, 0xb, 0x2, 0x2, 0x101, 0x102, 0x5, 0x16, 0xc, 0x2, 
       0x102, 0x104, 0x3, 0x2, 0x2, 0x2, 0x103, 0xf9, 0x3, 0x2, 0x2, 0x2, 
       0x103, 0xfe, 0x3, 0x2, 0x2, 0x2, 0x104, 0xd, 0x3, 0x2, 0x2, 0x2, 
       0x105, 0x106, 0x7, 0x8, 0x2, 0x2, 0x106, 0x108, 0x7, 0x3a, 0x2, 0x2, 
       0x107, 0x109, 0x5, 0x14, 0xb, 0x2, 0x108, 0x107, 0x3, 0x2, 0x2, 0x2, 
       0x109, 0x10a, 0x3, 0x2, 0x2, 0x2, 0x10a, 0x108, 0x3, 0x2, 0x2, 0x2, 
       0x10a, 0x10b, 0x3, 0x2, 0x2, 0x2, 0x10b, 0x10c, 0x3, 0x2, 0x2, 0x2, 
       0x10c, 0x10d, 0x7, 0x3b, 0x2, 0x2, 0x10d, 0xf, 0x3, 0x2, 0x2, 0x2, 
       0x10e, 0x10f, 0x7, 0x9, 0x2, 0x2, 0x10f, 0x111, 0x7, 0x3a, 0x2, 0x2, 
       0x110, 0x112, 0x5, 0x16, 0xc, 0x2, 0x111, 0x110, 0x3, 0x2, 0x2, 0x2, 
       0x112, 0x113, 0x3, 0x2, 0x2, 0x2, 0x113, 0x111, 0x3, 0x2, 0x2, 0x2, 
       0x113, 0x114, 0x3, 0x2, 0x2, 0x2, 0x114, 0x115, 0x3, 0x2, 0x2, 0x2, 
       0x115, 0x116, 0x7, 0x3b, 0x2, 0x2, 0x116, 0x11, 0x3, 0x2, 0x2, 0x2, 
       0x117, 0x118, 0x7, 0xa, 0x2, 0x2, 0x118, 0x11a, 0x7, 0x3a, 0x2, 0x2, 
       0x119, 0x11b, 0x5, 0x16, 0xc, 0x2, 0x11a, 0x119, 0x3, 0x2, 0x2, 0x2, 
       0x11b, 0x11c, 0x3, 0x2, 0x2, 0x2, 0x11c, 0x11a, 0x3, 0x2, 0x2, 0x2, 
       0x11c, 0x11d, 0x3, 0x2, 0x2, 0x2, 0x11d, 0x11e, 0x3, 0x2, 0x2, 0x2, 
       0x11e, 0x11f, 0x7, 0x3b, 0x2, 0x2, 0x11f, 0x13, 0x3, 0x2, 0x2, 0x2, 
       0x120, 0x125, 0x9, 0x2, 0x2, 0x2, 0x121, 0x122, 0x7, 0x35, 0x2, 0x2, 
       0x122, 0x124, 0x9, 0x2, 0x2, 0x2, 0x123, 0x121, 0x3, 0x2, 0x2, 0x2, 
       0x124, 0x127, 0x3, 0x2, 0x2, 0x2, 0x125, 0x123, 0x3, 0x2, 0x2, 0x2, 
       0x125, 0x126, 0x3, 0x2, 0x2, 0x2, 0x126, 0x15, 0x3, 0x2, 0x2, 0x2, 
       0x127, 0x125, 0x3, 0x2, 0x2, 0x2, 0x128, 0x129, 0x7, 0x46, 0x2, 0x2, 
       0x129, 0x17, 0x3, 0x2, 0x2, 0x2, 0x12a, 0x12c, 0x5, 0x1a, 0xe, 0x2, 
       0x12b, 0x12a, 0x3, 0x2, 0x2, 0x2, 0x12c, 0x12d, 0x3, 0x2, 0x2, 0x2, 
       0x12d, 0x12b, 0x3, 0x2, 0x2, 0x2, 0x12d, 0x12e, 0x3, 0x2, 0x2, 0x2, 
       0x12e, 0x19, 0x3, 0x2, 0x2, 0x2, 0x12f, 0x13a, 0x5, 0x2c, 0x17, 0x2, 
       0x130, 0x13a, 0x5, 0x2e, 0x18, 0x2, 0x131, 0x132, 0x7, 0xc, 0x2, 
       0x2, 0x132, 0x13a, 0x5, 0x2e, 0x18, 0x2, 0x133, 0x13a, 0x5, 0x26, 
       0x14, 0x2, 0x134, 0x135, 0x7, 0xc, 0x2, 0x2, 0x135, 0x13a, 0x5, 0x26, 
       0x14, 0x2, 0x136, 0x13a, 0x5, 0x2a, 0x16, 0x2, 0x137, 0x13a, 0x5, 
       0x24, 0x13, 0x2, 0x138, 0x13a, 0x5, 0x1c, 0xf, 0x2, 0x139, 0x12f, 
       0x3, 0x2, 0x2, 0x2, 0x139, 0x130, 0x3, 0x2, 0x2, 0x2, 0x139, 0x131, 
       0x3, 0x2, 0x2, 0x2, 0x139, 0x133, 0x3, 0x2, 0x2, 0x2, 0x139, 0x134, 
       0x3, 0x2, 0x2, 0x2, 0x139, 0x136, 0x3, 0x2, 0x2, 0x2, 0x139, 0x137, 
       0x3, 0x2, 0x2, 0x2, 0x139, 0x138, 0x3, 0x2, 0x2, 0x2, 0x13a, 0x1b, 
       0x3, 0x2, 0x2, 0x2, 0x13b, 0x13c, 0x7, 0x21, 0x2, 0x2, 0x13c, 0x140, 
       0x7, 0x3a, 0x2, 0x2, 0x13d, 0x13f, 0x5, 0x1e, 0x10, 0x2, 0x13e, 0x13d, 
       0x3, 0x2, 0x2, 0x2, 0x13f, 0x142, 0x3, 0x2, 0x2, 0x2, 0x140, 0x13e, 
       0x3, 0x2, 0x2, 0x2, 0x140, 0x141, 0x3, 0x2, 0x2, 0x2, 0x141, 0x143, 
       0x3, 0x2, 0x2, 0x2, 0x142, 0x140, 0x3, 0x2, 0x2, 0x2, 0x143, 0x144, 
       0x7, 0x3b, 0x2, 0x2, 0x144, 0x1d, 0x3, 0x2, 0x2, 0x2, 0x145, 0x157, 
       0x5, 0x2c, 0x17, 0x2, 0x146, 0x148, 0x7, 0xc, 0x2, 0x2, 0x147, 0x146, 
       0x3, 0x2, 0x2, 0x2, 0x147, 0x148, 0x3, 0x2, 0x2, 0x2, 0x148, 0x149, 
       0x3, 0x2, 0x2, 0x2, 0x149, 0x14a, 0x7, 0xe, 0x2, 0x2, 0x14a, 0x14c, 
       0x5, 0xbe, 0x60, 0x2, 0x14b, 0x14d, 0x5, 0x3e, 0x20, 0x2, 0x14c, 
       0x14b, 0x3, 0x2, 0x2, 0x2, 0x14c, 0x14d, 0x3, 0x2, 0x2, 0x2, 0x14d, 
       0x14e, 0x3, 0x2, 0x2, 0x2, 0x14e, 0x14f, 0x5, 0x30, 0x19, 0x2, 0x14f, 
       0x150, 0x7, 0x23, 0x2, 0x2, 0x150, 0x151, 0x5, 0x46, 0x24, 0x2, 0x151, 
       0x157, 0x3, 0x2, 0x2, 0x2, 0x152, 0x157, 0x5, 0x26, 0x14, 0x2, 0x153, 
       0x154, 0x7, 0xc, 0x2, 0x2, 0x154, 0x157, 0x5, 0x26, 0x14, 0x2, 0x155, 
       0x157, 0x5, 0x20, 0x11, 0x2, 0x156, 0x145, 0x3, 0x2, 0x2, 0x2, 0x156, 
       0x147, 0x3, 0x2, 0x2, 0x2, 0x156, 0x152, 0x3, 0x2, 0x2, 0x2, 0x156, 
       0x153, 0x3, 0x2, 0x2, 0x2, 0x156, 0x155, 0x3, 0x2, 0x2, 0x2, 0x157, 
       0x1f, 0x3, 0x2, 0x2, 0x2, 0x158, 0x15a, 0x7, 0x20, 0x2, 0x2, 0x159, 
       0x15b, 0x5, 0x3e, 0x20, 0x2, 0x15a, 0x159, 0x3, 0x2, 0x2, 0x2, 0x15a, 
       0x15b, 0x3, 0x2, 0x2, 0x2, 0x15b, 0x15c, 0x3, 0x2, 0x2, 0x2, 0x15c, 
       0x15d, 0x5, 0x46, 0x24, 0x2, 0x15d, 0x15e, 0x7, 0x1c, 0x2, 0x2, 0x15e, 
       0x15f, 0x5, 0x46, 0x24, 0x2, 0x15f, 0x163, 0x7, 0x3a, 0x2, 0x2, 0x160, 
       0x162, 0x5, 0x22, 0x12, 0x2, 0x161, 0x160, 0x3, 0x2, 0x2, 0x2, 0x162, 
       0x165, 0x3, 0x2, 0x2, 0x2, 0x163, 0x161, 0x3, 0x2, 0x2, 0x2, 0x163, 
       0x164, 0x3, 0x2, 0x2, 0x2, 0x164, 0x166, 0x3, 0x2, 0x2, 0x2, 0x165, 
       0x163, 0x3, 0x2, 0x2, 0x2, 0x166, 0x167, 0x7, 0x3b, 0x2, 0x2, 0x167, 
       0x177, 0x3, 0x2, 0x2, 0x2, 0x168, 0x16a, 0x7, 0x20, 0x2, 0x2, 0x169, 
       0x16b, 0x5, 0x3e, 0x20, 0x2, 0x16a, 0x169, 0x3, 0x2, 0x2, 0x2, 0x16a, 
       0x16b, 0x3, 0x2, 0x2, 0x2, 0x16b, 0x16c, 0x3, 0x2, 0x2, 0x2, 0x16c, 
       0x16d, 0x5, 0x46, 0x24, 0x2, 0x16d, 0x171, 0x7, 0x3a, 0x2, 0x2, 0x16e, 
       0x170, 0x5, 0x22, 0x12, 0x2, 0x16f, 0x16e, 0x3, 0x2, 0x2, 0x2, 0x170, 
       0x173, 0x3, 0x2, 0x2, 0x2, 0x171, 0x16f, 0x3, 0x2, 0x2, 0x2, 0x171, 
       0x172, 0x3, 0x2, 0x2, 0x2, 0x172, 0x174, 0x3, 0x2, 0x2, 0x2, 0x173, 
       0x171, 0x3, 0x2, 0x2, 0x2, 0x174, 0x175, 0x7, 0x3b, 0x2, 0x2, 0x175, 
       0x177, 0x3, 0x2, 0x2, 0x2, 0x176, 0x158, 0x3, 0x2, 0x2, 0x2, 0x176, 
       0x168, 0x3, 0x2, 0x2, 0x2, 0x177, 0x21, 0x3, 0x2, 0x2, 0x2, 0x178, 
       0x179, 0x7, 0xe, 0x2, 0x2, 0x179, 0x17b, 0x5, 0xbe, 0x60, 0x2, 0x17a, 
       0x17c, 0x5, 0x3e, 0x20, 0x2, 0x17b, 0x17a, 0x3, 0x2, 0x2, 0x2, 0x17b, 
       0x17c, 0x3, 0x2, 0x2, 0x2, 0x17c, 0x17d, 0x3, 0x2, 0x2, 0x2, 0x17d, 
       0x17e, 0x5, 0x30, 0x19, 0x2, 0x17e, 0x17f, 0x7, 0x23, 0x2, 0x2, 0x17f, 
       0x180, 0x5, 0x46, 0x24, 0x2, 0x180, 0x23, 0x3, 0x2, 0x2, 0x2, 0x181, 
       0x182, 0x7, 0x17, 0x2, 0x2, 0x182, 0x184, 0x5, 0x3e, 0x20, 0x2, 0x183, 
       0x185, 0x5, 0x30, 0x19, 0x2, 0x184, 0x183, 0x3, 0x2, 0x2, 0x2, 0x184, 
       0x185, 0x3, 0x2, 0x2, 0x2, 0x185, 0x186, 0x3, 0x2, 0x2, 0x2, 0x186, 
       0x18a, 0x7, 0x3a, 0x2, 0x2, 0x187, 0x189, 0x5, 0x1a, 0xe, 0x2, 0x188, 
       0x187, 0x3, 0x2, 0x2, 0x2, 0x189, 0x18c, 0x3, 0x2, 0x2, 0x2, 0x18a, 
       0x188, 0x3, 0x2, 0x2, 0x2, 0x18a, 0x18b, 0x3, 0x2, 0x2, 0x2, 0x18b, 
       0x18d, 0x3, 0x2, 0x2, 0x2, 0x18c, 0x18a, 0x3, 0x2, 0x2, 0x2, 0x18d, 
       0x18e, 0x7, 0x3b, 0x2, 0x2, 0x18e, 0x25, 0x3, 0x2, 0x2, 0x2, 0x18f, 
       0x190, 0x7, 0x1f, 0x2, 0x2, 0x190, 0x192, 0x5, 0xbe, 0x60, 0x2, 0x191, 
       0x193, 0x5, 0x3e, 0x20, 0x2, 0x192, 0x191, 0x3, 0x2, 0x2, 0x2, 0x192, 
       0x193, 0x3, 0x2, 0x2, 0x2, 0x193, 0x194, 0x3, 0x2, 0x2, 0x2, 0x194, 
       0x198, 0x7, 0x3a, 0x2, 0x2, 0x195, 0x197, 0x5, 0x28, 0x15, 0x2, 0x196, 
       0x195, 0x3, 0x2, 0x2, 0x2, 0x197, 0x19a, 0x3, 0x2, 0x2, 0x2, 0x198, 
       0x196, 0x3, 0x2, 0x2, 0x2, 0x198, 0x199, 0x3, 0x2, 0x2, 0x2, 0x199, 
       0x19b, 0x3, 0x2, 0x2, 0x2, 0x19a, 0x198, 0x3, 0x2, 0x2, 0x2, 0x19b, 
       0x19c, 0x7, 0x3b, 0x2, 0x2, 0x19c, 0x27, 0x3, 0x2, 0x2, 0x2, 0x19d, 
       0x19e, 0x7, 0xe, 0x2, 0x2, 0x19e, 0x1a0, 0x5, 0xbe, 0x60, 0x2, 0x19f, 
       0x1a1, 0x5, 0x3e, 0x20, 0x2, 0x1a0, 0x19f, 0x3, 0x2, 0x2, 0x2, 0x1a0, 
       0x1a1, 0x3, 0x2, 0x2, 0x2, 0x1a1, 0x1a2, 0x3, 0x2, 0x2, 0x2, 0x1a2, 
       0x1a3, 0x5, 0x30, 0x19, 0x2, 0x1a3, 0x1a4, 0x7, 0x23, 0x2, 0x2, 0x1a4, 
       0x1a5, 0x5, 0x46, 0x24, 0x2, 0x1a5, 0x29, 0x3, 0x2, 0x2, 0x2, 0x1a6, 
       0x1a8, 0x7, 0x20, 0x2, 0x2, 0x1a7, 0x1a9, 0x5, 0x3e, 0x20, 0x2, 0x1a8, 
       0x1a7, 0x3, 0x2, 0x2, 0x2, 0x1a8, 0x1a9, 0x3, 0x2, 0x2, 0x2, 0x1a9, 
       0x1aa, 0x3, 0x2, 0x2, 0x2, 0x1aa, 0x1ab, 0x5, 0x46, 0x24, 0x2, 0x1ab, 
       0x1ac, 0x7, 0x1c, 0x2, 0x2, 0x1ac, 0x1ad, 0x5, 0x46, 0x24, 0x2, 0x1ad, 
       0x1b1, 0x7, 0x3a, 0x2, 0x2, 0x1ae, 0x1b0, 0x5, 0x2e, 0x18, 0x2, 0x1af, 
       0x1ae, 0x3, 0x2, 0x2, 0x2, 0x1b0, 0x1b3, 0x3, 0x2, 0x2, 0x2, 0x1b1, 
       0x1af, 0x3, 0x2, 0x2, 0x2, 0x1b1, 0x1b2, 0x3, 0x2, 0x2, 0x2, 0x1b2, 
       0x1b4, 0x3, 0x2, 0x2, 0x2, 0x1b3, 0x1b1, 0x3, 0x2, 0x2, 0x2, 0x1b4, 
       0x1b5, 0x7, 0x3b, 0x2, 0x2, 0x1b5, 0x1c5, 0x3, 0x2, 0x2, 0x2, 0x1b6, 
       0x1b8, 0x7, 0x20, 0x2, 0x2, 0x1b7, 0x1b9, 0x5, 0x3e, 0x20, 0x2, 0x1b8, 
       0x1b7, 0x3, 0x2, 0x2, 0x2, 0x1b8, 0x1b9, 0x3, 0x2, 0x2, 0x2, 0x1b9, 
       0x1ba, 0x3, 0x2, 0x2, 0x2, 0x1ba, 0x1bb, 0x5, 0x46, 0x24, 0x2, 0x1bb, 
       0x1bf, 0x7, 0x3a, 0x2, 0x2, 0x1bc, 0x1be, 0x5, 0x2e, 0x18, 0x2, 0x1bd, 
       0x1bc, 0x3, 0x2, 0x2, 0x2, 0x1be, 0x1c1, 0x3, 0x2, 0x2, 0x2, 0x1bf, 
       0x1bd, 0x3, 0x2, 0x2, 0x2, 0x1bf, 0x1c0, 0x3, 0x2, 0x2, 0x2, 0x1c0, 
       0x1c2, 0x3, 0x2, 0x2, 0x2, 0x1c1, 0x1bf, 0x3, 0x2, 0x2, 0x2, 0x1c2, 
       0x1c3, 0x7, 0x3b, 0x2, 0x2, 0x1c3, 0x1c5, 0x3, 0x2, 0x2, 0x2, 0x1c4, 
       0x1a6, 0x3, 0x2, 0x2, 0x2, 0x1c4, 0x1b6, 0x3, 0x2, 0x2, 0x2, 0x1c5, 
       0x2b, 0x3, 0x2, 0x2, 0x2, 0x1c6, 0x1cc, 0x5, 0x38, 0x1d, 0x2, 0x1c7, 
       0x1c8, 0x7, 0xd, 0x2, 0x2, 0x1c8, 0x1cc, 0x5, 0x3a, 0x1e, 0x2, 0x1c9, 
       0x1ca, 0x7, 0xc, 0x2, 0x2, 0x1ca, 0x1cc, 0x5, 0x3a, 0x1e, 0x2, 0x1cb, 
       0x1c6, 0x3, 0x2, 0x2, 0x2, 0x1cb, 0x1c7, 0x3, 0x2, 0x2, 0x2, 0x1cb, 
       0x1c9, 0x3, 0x2, 0x2, 0x2, 0x1cc, 0x2d, 0x3, 0x2, 0x2, 0x2, 0x1cd, 
       0x1ce, 0x7, 0xe, 0x2, 0x2, 0x1ce, 0x1d0, 0x5, 0xbe, 0x60, 0x2, 0x1cf, 
       0x1d1, 0x5, 0x3e, 0x20, 0x2, 0x1d0, 0x1cf, 0x3, 0x2, 0x2, 0x2, 0x1d0, 
       0x1d1, 0x3, 0x2, 0x2, 0x2, 0x1d1, 0x1d2, 0x3, 0x2, 0x2, 0x2, 0x1d2, 
       0x1d3, 0x5, 0x30, 0x19, 0x2, 0x1d3, 0x1d4, 0x7, 0x23, 0x2, 0x2, 0x1d4, 
       0x1d5, 0x5, 0x46, 0x24, 0x2, 0x1d5, 0x1d6, 0x5, 0x92, 0x4a, 0x2, 
       0x1d6, 0x2f, 0x3, 0x2, 0x2, 0x2, 0x1d7, 0x1e0, 0x7, 0x3c, 0x2, 0x2, 
       0x1d8, 0x1dd, 0x5, 0x32, 0x1a, 0x2, 0x1d9, 0x1da, 0x7, 0x37, 0x2, 
       0x2, 0x1da, 0x1dc, 0x5, 0x32, 0x1a, 0x2, 0x1db, 0x1d9, 0x3, 0x2, 
       0x2, 0x2, 0x1dc, 0x1df, 0x3, 0x2, 0x2, 0x2, 0x1dd, 0x1db, 0x3, 0x2, 
       0x2, 0x2, 0x1dd, 0x1de, 0x3, 0x2, 0x2, 0x2, 0x1de, 0x1e1, 0x3, 0x2, 
       0x2, 0x2, 0x1df, 0x1dd, 0x3, 0x2, 0x2, 0x2, 0x1e0, 0x1d8, 0x3, 0x2, 
       0x2, 0x2, 0x1e0, 0x1e1, 0x3, 0x2, 0x2, 0x2, 0x1e1, 0x1e2, 0x3, 0x2, 
       0x2, 0x2, 0x1e2, 0x1e3, 0x7, 0x3d, 0x2, 0x2, 0x1e3, 0x31, 0x3, 0x2, 
       0x2, 0x2, 0x1e4, 0x1e5, 0x7, 0x42, 0x2, 0x2, 0x1e5, 0x1e6, 0x7, 0x39, 
       0x2, 0x2, 0x1e6, 0x1e7, 0x5, 0x46, 0x24, 0x2, 0x1e7, 0x33, 0x3, 0x2, 
       0x2, 0x2, 0x1e8, 0x1e9, 0x7, 0xc, 0x2, 0x2, 0x1e9, 0x1ec, 0x5, 0x36, 
       0x1c, 0x2, 0x1ea, 0x1ec, 0x5, 0x36, 0x1c, 0x2, 0x1eb, 0x1e8, 0x3, 
       0x2, 0x2, 0x2, 0x1eb, 0x1ea, 0x3, 0x2, 0x2, 0x2, 0x1ec, 0x35, 0x3, 
       0x2, 0x2, 0x2, 0x1ed, 0x1f0, 0x5, 0x3a, 0x1e, 0x2, 0x1ee, 0x1f0, 
       0x5, 0x3c, 0x1f, 0x2, 0x1ef, 0x1ed, 0x3, 0x2, 0x2, 0x2, 0x1ef, 0x1ee, 
       0x3, 0x2, 0x2, 0x2, 0x1f0, 0x37, 0x3, 0x2, 0x2, 0x2, 0x1f1, 0x1f2, 
       0x7, 0xc, 0x2, 0x2, 0x1f2, 0x1f5, 0x5, 0x3c, 0x1f, 0x2, 0x1f3, 0x1f5, 
       0x5, 0x3c, 0x1f, 0x2, 0x1f4, 0x1f1, 0x3, 0x2, 0x2, 0x2, 0x1f4, 0x1f3, 
       0x3, 0x2, 0x2, 0x2, 0x1f5, 0x39, 0x3, 0x2, 0x2, 0x2, 0x1f6, 0x1f7, 
       0x5, 0xbe, 0x60, 0x2, 0x1f7, 0x1f8, 0x7, 0x39, 0x2, 0x2, 0x1f8, 0x1f9, 
       0x5, 0x46, 0x24, 0x2, 0x1f9, 0x3b, 0x3, 0x2, 0x2, 0x2, 0x1fa, 0x1fb, 
       0x7, 0xf, 0x2, 0x2, 0x1fb, 0x1fd, 0x5, 0xbe, 0x60, 0x2, 0x1fc, 0x1fe, 
       0x5, 0x3e, 0x20, 0x2, 0x1fd, 0x1fc, 0x3, 0x2, 0x2, 0x2, 0x1fd, 0x1fe, 
       0x3, 0x2, 0x2, 0x2, 0x1fe, 0x201, 0x3, 0x2, 0x2, 0x2, 0x1ff, 0x200, 
       0x7, 0x36, 0x2, 0x2, 0x200, 0x202, 0x5, 0x46, 0x24, 0x2, 0x201, 0x1ff, 
       0x3, 0x2, 0x2, 0x2, 0x201, 0x202, 0x3, 0x2, 0x2, 0x2, 0x202, 0x3d, 
       0x3, 0x2, 0x2, 0x2, 0x203, 0x204, 0x7, 0x3e, 0x2, 0x2, 0x204, 0x209, 
       0x5, 0x40, 0x21, 0x2, 0x205, 0x206, 0x7, 0x37, 0x2, 0x2, 0x206, 0x208, 
       0x5, 0x40, 0x21, 0x2, 0x207, 0x205, 0x3, 0x2, 0x2, 0x2, 0x208, 0x20b, 
       0x3, 0x2, 0x2, 0x2, 0x209, 0x207, 0x3, 0x2, 0x2, 0x2, 0x209, 0x20a, 
       0x3, 0x2, 0x2, 0x2, 0x20a, 0x20c, 0x3, 0x2, 0x2, 0x2, 0x20b, 0x209, 
       0x3, 0x2, 0x2, 0x2, 0x20c, 0x20d, 0x7, 0x3f, 0x2, 0x2, 0x20d, 0x3f, 
       0x3, 0x2, 0x2, 0x2, 0x20e, 0x211, 0x5, 0x42, 0x22, 0x2, 0x20f, 0x210, 
       0x7, 0x39, 0x2, 0x2, 0x210, 0x212, 0x5, 0x44, 0x23, 0x2, 0x211, 0x20f, 
       0x3, 0x2, 0x2, 0x2, 0x211, 0x212, 0x3, 0x2, 0x2, 0x2, 0x212, 0x41, 
       0x3, 0x2, 0x2, 0x2, 0x213, 0x214, 0x7, 0x40, 0x2, 0x2, 0x214, 0x215, 
       0x7, 0x42, 0x2, 0x2, 0x215, 0x43, 0x3, 0x2, 0x2, 0x2, 0x216, 0x21b, 
       0x5, 0x46, 0x24, 0x2, 0x217, 0x218, 0x7, 0x2e, 0x2, 0x2, 0x218, 0x21a, 
       0x5, 0x46, 0x24, 0x2, 0x219, 0x217, 0x3, 0x2, 0x2, 0x2, 0x21a, 0x21d, 
       0x3, 0x2, 0x2, 0x2, 0x21b, 0x219, 0x3, 0x2, 0x2, 0x2, 0x21b, 0x21c, 
       0x3, 0x2, 0x2, 0x2, 0x21c, 0x45, 0x3, 0x2, 0x2, 0x2, 0x21d, 0x21b, 
       0x3, 0x2, 0x2, 0x2, 0x21e, 0x21f, 0x5, 0x48, 0x25, 0x2, 0x21f, 0x47, 
       0x3, 0x2, 0x2, 0x2, 0x220, 0x221, 0x7, 0x10, 0x2, 0x2, 0x221, 0x222, 
       0x5, 0x3e, 0x20, 0x2, 0x222, 0x223, 0x5, 0x4a, 0x26, 0x2, 0x223, 
       0x226, 0x3, 0x2, 0x2, 0x2, 0x224, 0x226, 0x5, 0x4a, 0x26, 0x2, 0x225, 
       0x220, 0x3, 0x2, 0x2, 0x2, 0x225, 0x224, 0x3, 0x2, 0x2, 0x2, 0x226, 
       0x49, 0x3, 0x2, 0x2, 0x2, 0x227, 0x22a, 0x5, 0x4c, 0x27, 0x2, 0x228, 
       0x229, 0x7, 0x23, 0x2, 0x2, 0x229, 0x22b, 0x5, 0x4a, 0x26, 0x2, 0x22a, 
       0x228, 0x3, 0x2, 0x2, 0x2, 0x22a, 0x22b, 0x3, 0x2, 0x2, 0x2, 0x22b, 
       0x4b, 0x3, 0x2, 0x2, 0x2, 0x22c, 0x22d, 0x7, 0x34, 0x2, 0x2, 0x22d, 
       0x230, 0x5, 0x4c, 0x27, 0x2, 0x22e, 0x230, 0x5, 0x4e, 0x28, 0x2, 
       0x22f, 0x22c, 0x3, 0x2, 0x2, 0x2, 0x22f, 0x22e, 0x3, 0x2, 0x2, 0x2, 
       0x230, 0x4d, 0x3, 0x2, 0x2, 0x2, 0x231, 0x232, 0x8, 0x28, 0x1, 0x2, 
       0x232, 0x233, 0x5, 0x50, 0x29, 0x2, 0x233, 0x238, 0x3, 0x2, 0x2, 
       0x2, 0x234, 0x235, 0xc, 0x4, 0x2, 0x2, 0x235, 0x237, 0x5, 0x50, 0x29, 
       0x2, 0x236, 0x234, 0x3, 0x2, 0x2, 0x2, 0x237, 0x23a, 0x3, 0x2, 0x2, 
       0x2, 0x238, 0x236, 0x3, 0x2, 0x2, 0x2, 0x238, 0x239, 0x3, 0x2, 0x2, 
       0x2, 0x239, 0x4f, 0x3, 0x2, 0x2, 0x2, 0x23a, 0x238, 0x3, 0x2, 0x2, 
       0x2, 0x23b, 0x244, 0x5, 0x54, 0x2b, 0x2, 0x23c, 0x244, 0x5, 0x56, 
       0x2c, 0x2, 0x23d, 0x244, 0x5, 0x5c, 0x2f, 0x2, 0x23e, 0x244, 0x5, 
       0x5e, 0x30, 0x2, 0x23f, 0x244, 0x5, 0x52, 0x2a, 0x2, 0x240, 0x241, 
       0x7, 0x40, 0x2, 0x2, 0x241, 0x244, 0x7, 0x42, 0x2, 0x2, 0x242, 0x244, 
       0x5, 0xbe, 0x60, 0x2, 0x243, 0x23b, 0x3, 0x2, 0x2, 0x2, 0x243, 0x23c, 
       0x3, 0x2, 0x2, 0x2, 0x243, 0x23d, 0x3, 0x2, 0x2, 0x2, 0x243, 0x23e, 
       0x3, 0x2, 0x2, 0x2, 0x243, 0x23f, 0x3, 0x2, 0x2, 0x2, 0x243, 0x240, 
       0x3, 0x2, 0x2, 0x2, 0x243, 0x242, 0x3, 0x2, 0x2, 0x2, 0x244, 0x51, 
       0x3, 0x2, 0x2, 0x2, 0x245, 0x246, 0x7, 0x40, 0x2, 0x2, 0x246, 0x249, 
       0x7, 0x42, 0x2, 0x2, 0x247, 0x249, 0x7, 0x42, 0x2, 0x2, 0x248, 0x245, 
       0x3, 0x2, 0x2, 0x2, 0x248, 0x247, 0x3, 0x2, 0x2, 0x2, 0x249, 0x24a, 
       0x3, 0x2, 0x2, 0x2, 0x24a, 0x24b, 0x7, 0x35, 0x2, 0x2, 0x24b, 0x24c, 
       0x7, 0x42, 0x2, 0x2, 0x24c, 0x53, 0x3, 0x2, 0x2, 0x2, 0x24d, 0x24e, 
       0x7, 0x3e, 0x2, 0x2, 0x24e, 0x254, 0x5, 0x46, 0x24, 0x2, 0x24f, 0x251, 
       0x7, 0x37, 0x2, 0x2, 0x250, 0x252, 0x7, 0x2f, 0x2, 0x2, 0x251, 0x250, 
       0x3, 0x2, 0x2, 0x2, 0x251, 0x252, 0x3, 0x2, 0x2, 0x2, 0x252, 0x253, 
       0x3, 0x2, 0x2, 0x2, 0x253, 0x255, 0x7, 0x43, 0x2, 0x2, 0x254, 0x24f, 
       0x3, 0x2, 0x2, 0x2, 0x254, 0x255, 0x3, 0x2, 0x2, 0x2, 0x255, 0x256, 
       0x3, 0x2, 0x2, 0x2, 0x256, 0x257, 0x7, 0x3f, 0x2, 0x2, 0x257, 0x55, 
       0x3, 0x2, 0x2, 0x2, 0x258, 0x259, 0x7, 0x11, 0x2, 0x2, 0x259, 0x25e, 
       0x7, 0x3a, 0x2, 0x2, 0x25a, 0x25c, 0x5, 0x58, 0x2d, 0x2, 0x25b, 0x25d, 
       0x7, 0x37, 0x2, 0x2, 0x25c, 0x25b, 0x3, 0x2, 0x2, 0x2, 0x25c, 0x25d, 
       0x3, 0x2, 0x2, 0x2, 0x25d, 0x25f, 0x3, 0x2, 0x2, 0x2, 0x25e, 0x25a, 
       0x3, 0x2, 0x2, 0x2, 0x25e, 0x25f, 0x3, 0x2, 0x2, 0x2, 0x25f, 0x260, 
       0x3, 0x2, 0x2, 0x2, 0x260, 0x261, 0x7, 0x3b, 0x2, 0x2, 0x261, 0x57, 
       0x3, 0x2, 0x2, 0x2, 0x262, 0x267, 0x5, 0x5a, 0x2e, 0x2, 0x263, 0x264, 
       0x7, 0x37, 0x2, 0x2, 0x264, 0x266, 0x5, 0x5a, 0x2e, 0x2, 0x265, 0x263, 
       0x3, 0x2, 0x2, 0x2, 0x266, 0x269, 0x3, 0x2, 0x2, 0x2, 0x267, 0x265, 
       0x3, 0x2, 0x2, 0x2, 0x267, 0x268, 0x3, 0x2, 0x2, 0x2, 0x268, 0x59, 
       0x3, 0x2, 0x2, 0x2, 0x269, 0x267, 0x3, 0x2, 0x2, 0x2, 0x26a, 0x26b, 
       0x5, 0xbe, 0x60, 0x2, 0x26b, 0x26c, 0x7, 0x39, 0x2, 0x2, 0x26c, 0x26d, 
       0x5, 0x46, 0x24, 0x2, 0x26d, 0x5b, 0x3, 0x2, 0x2, 0x2, 0x26e, 0x277, 
       0x7, 0x3c, 0x2, 0x2, 0x26f, 0x274, 0x5, 0x46, 0x24, 0x2, 0x270, 0x271, 
       0x7, 0x37, 0x2, 0x2, 0x271, 0x273, 0x5, 0x46, 0x24, 0x2, 0x272, 0x270, 
       0x3, 0x2, 0x2, 0x2, 0x273, 0x276, 0x3, 0x2, 0x2, 0x2, 0x274, 0x272, 
       0x3, 0x2, 0x2, 0x2, 0x274, 0x275, 0x3, 0x2, 0x2, 0x2, 0x275, 0x278, 
       0x3, 0x2, 0x2, 0x2, 0x276, 0x274, 0x3, 0x2, 0x2, 0x2, 0x277, 0x26f, 
       0x3, 0x2, 0x2, 0x2, 0x277, 0x278, 0x3, 0x2, 0x2, 0x2, 0x278, 0x279, 
       0x3, 0x2, 0x2, 0x2, 0x279, 0x27a, 0x7, 0x3d, 0x2, 0x2, 0x27a, 0x5d, 
       0x3, 0x2, 0x2, 0x2, 0x27b, 0x27c, 0x7, 0x12, 0x2, 0x2, 0x27c, 0x281, 
       0x7, 0x3a, 0x2, 0x2, 0x27d, 0x27f, 0x5, 0x60, 0x31, 0x2, 0x27e, 0x280, 
       0x7, 0x37, 0x2, 0x2, 0x27f, 0x27e, 0x3, 0x2, 0x2, 0x2, 0x27f, 0x280, 
       0x3, 0x2, 0x2, 0x2, 0x280, 0x282, 0x3, 0x2, 0x2, 0x2, 0x281, 0x27d, 
       0x3, 0x2, 0x2, 0x2, 0x281, 0x282, 0x3, 0x2, 0x2, 0x2, 0x282, 0x283, 
       0x3, 0x2, 0x2, 0x2, 0x283, 0x284, 0x7, 0x3b, 0x2, 0x2, 0x284, 0x5f, 
       0x3, 0x2, 0x2, 0x2, 0x285, 0x28a, 0x5, 0x62, 0x32, 0x2, 0x286, 0x287, 
       0x7, 0x37, 0x2, 0x2, 0x287, 0x289, 0x5, 0x62, 0x32, 0x2, 0x288, 0x286, 
       0x3, 0x2, 0x2, 0x2, 0x289, 0x28c, 0x3, 0x2, 0x2, 0x2, 0x28a, 0x288, 
       0x3, 0x2, 0x2, 0x2, 0x28a, 0x28b, 0x3, 0x2, 0x2, 0x2, 0x28b, 0x61, 
       0x3, 0x2, 0x2, 0x2, 0x28c, 0x28a, 0x3, 0x2, 0x2, 0x2, 0x28d, 0x28f, 
       0x5, 0xbe, 0x60, 0x2, 0x28e, 0x290, 0x5, 0x46, 0x24, 0x2, 0x28f, 
       0x28e, 0x3, 0x2, 0x2, 0x2, 0x28f, 0x290, 0x3, 0x2, 0x2, 0x2, 0x290, 
       0x63, 0x3, 0x2, 0x2, 0x2, 0x291, 0x294, 0x5, 0x66, 0x34, 0x2, 0x292, 
       0x294, 0x5, 0x68, 0x35, 0x2, 0x293, 0x291, 0x3, 0x2, 0x2, 0x2, 0x293, 
       0x292, 0x3, 0x2, 0x2, 0x2, 0x294, 0x65, 0x3, 0x2, 0x2, 0x2, 0x295, 
       0x29b, 0x5, 0x6c, 0x37, 0x2, 0x296, 0x29b, 0x5, 0x9e, 0x50, 0x2, 
       0x297, 0x29b, 0x5, 0x6e, 0x38, 0x2, 0x298, 0x29b, 0x5, 0x70, 0x39, 
       0x2, 0x299, 0x29b, 0x5, 0x72, 0x3a, 0x2, 0x29a, 0x295, 0x3, 0x2, 
       0x2, 0x2, 0x29a, 0x296, 0x3, 0x2, 0x2, 0x2, 0x29a, 0x297, 0x3, 0x2, 
       0x2, 0x2, 0x29a, 0x298, 0x3, 0x2, 0x2, 0x2, 0x29a, 0x299, 0x3, 0x2, 
       0x2, 0x2, 0x29b, 0x67, 0x3, 0x2, 0x2, 0x2, 0x29c, 0x2a3, 0x5, 0x92, 
       0x4a, 0x2, 0x29d, 0x2a3, 0x5, 0x74, 0x3b, 0x2, 0x29e, 0x2a3, 0x5, 
       0x76, 0x3c, 0x2, 0x29f, 0x2a3, 0x5, 0x80, 0x41, 0x2, 0x2a0, 0x2a3, 
       0x5, 0x82, 0x42, 0x2, 0x2a1, 0x2a3, 0x5, 0x90, 0x49, 0x2, 0x2a2, 
       0x29c, 0x3, 0x2, 0x2, 0x2, 0x2a2, 0x29d, 0x3, 0x2, 0x2, 0x2, 0x2a2, 
       0x29e, 0x3, 0x2, 0x2, 0x2, 0x2a2, 0x29f, 0x3, 0x2, 0x2, 0x2, 0x2a2, 
       0x2a0, 0x3, 0x2, 0x2, 0x2, 0x2a2, 0x2a1, 0x3, 0x2, 0x2, 0x2, 0x2a3, 
       0x69, 0x3, 0x2, 0x2, 0x2, 0x2a4, 0x2a9, 0x5, 0xbe, 0x60, 0x2, 0x2a5, 
       0x2a6, 0x7, 0x35, 0x2, 0x2, 0x2a6, 0x2a8, 0x9, 0x3, 0x2, 0x2, 0x2a7, 
       0x2a5, 0x3, 0x2, 0x2, 0x2, 0x2a8, 0x2ab, 0x3, 0x2, 0x2, 0x2, 0x2a9, 
       0x2a7, 0x3, 0x2, 0x2, 0x2, 0x2a9, 0x2aa, 0x3, 0x2, 0x2, 0x2, 0x2aa, 
       0x2bb, 0x3, 0x2, 0x2, 0x2, 0x2ab, 0x2a9, 0x3, 0x2, 0x2, 0x2, 0x2ac, 
       0x2ad, 0x7, 0x30, 0x2, 0x2, 0x2ad, 0x2bb, 0x5, 0xa8, 0x55, 0x2, 0x2ae, 
       0x2af, 0x7, 0x3c, 0x2, 0x2, 0x2af, 0x2b0, 0x7, 0x30, 0x2, 0x2, 0x2b0, 
       0x2b1, 0x5, 0xa8, 0x55, 0x2, 0x2b1, 0x2b6, 0x7, 0x3d, 0x2, 0x2, 0x2b2, 
       0x2b3, 0x7, 0x35, 0x2, 0x2, 0x2b3, 0x2b5, 0x9, 0x3, 0x2, 0x2, 0x2b4, 
       0x2b2, 0x3, 0x2, 0x2, 0x2, 0x2b5, 0x2b8, 0x3, 0x2, 0x2, 0x2, 0x2b6, 
       0x2b4, 0x3, 0x2, 0x2, 0x2, 0x2b6, 0x2b7, 0x3, 0x2, 0x2, 0x2, 0x2b7, 
       0x2bb, 0x3, 0x2, 0x2, 0x2, 0x2b8, 0x2b6, 0x3, 0x2, 0x2, 0x2, 0x2b9, 
       0x2bb, 0x5, 0xb8, 0x5d, 0x2, 0x2ba, 0x2a4, 0x3, 0x2, 0x2, 0x2, 0x2ba, 
       0x2ac, 0x3, 0x2, 0x2, 0x2, 0x2ba, 0x2ae, 0x3, 0x2, 0x2, 0x2, 0x2ba, 
       0x2b9, 0x3, 0x2, 0x2, 0x2, 0x2bb, 0x6b, 0x3, 0x2, 0x2, 0x2, 0x2bc, 
       0x2bd, 0x5, 0x6a, 0x36, 0x2, 0x2bd, 0x2be, 0x7, 0x25, 0x2, 0x2, 0x2be, 
       0x2bf, 0x5, 0x64, 0x33, 0x2, 0x2bf, 0x6d, 0x3, 0x2, 0x2, 0x2, 0x2c0, 
       0x2c1, 0x7, 0x19, 0x2, 0x2, 0x2c1, 0x2c2, 0x5, 0x66, 0x34, 0x2, 0x2c2, 
       0x6f, 0x3, 0x2, 0x2, 0x2, 0x2c3, 0x2c4, 0x7, 0x1d, 0x2, 0x2, 0x2c4, 
       0x71, 0x3, 0x2, 0x2, 0x2, 0x2c5, 0x2c6, 0x7, 0x1e, 0x2, 0x2, 0x2c6, 
       0x73, 0x3, 0x2, 0x2, 0x2, 0x2c7, 0x2c8, 0x7, 0x1a, 0x2, 0x2, 0x2c8, 
       0x2c9, 0x5, 0x66, 0x34, 0x2, 0x2c9, 0x2cf, 0x5, 0x92, 0x4a, 0x2, 
       0x2ca, 0x2cd, 0x7, 0x1b, 0x2, 0x2, 0x2cb, 0x2ce, 0x5, 0x92, 0x4a, 
       0x2, 0x2cc, 0x2ce, 0x5, 0x74, 0x3b, 0x2, 0x2cd, 0x2cb, 0x3, 0x2, 
       0x2, 0x2, 0x2cd, 0x2cc, 0x3, 0x2, 0x2, 0x2, 0x2ce, 0x2d0, 0x3, 0x2, 
       0x2, 0x2, 0x2cf, 0x2ca, 0x3, 0x2, 0x2, 0x2, 0x2cf, 0x2d0, 0x3, 0x2, 
       0x2, 0x2, 0x2d0, 0x75, 0x3, 0x2, 0x2, 0x2, 0x2d1, 0x2d2, 0x7, 0x1c, 
       0x2, 0x2, 0x2d2, 0x2d3, 0x5, 0x8c, 0x47, 0x2, 0x2d3, 0x2d4, 0x7, 
       0xb, 0x2, 0x2, 0x2d4, 0x2d5, 0x5, 0x66, 0x34, 0x2, 0x2d5, 0x2d6, 
       0x5, 0x92, 0x4a, 0x2, 0x2d6, 0x2dd, 0x3, 0x2, 0x2, 0x2, 0x2d7, 0x2d9, 
       0x7, 0x1c, 0x2, 0x2, 0x2d8, 0x2da, 0x5, 0x66, 0x34, 0x2, 0x2d9, 0x2d8, 
       0x3, 0x2, 0x2, 0x2, 0x2d9, 0x2da, 0x3, 0x2, 0x2, 0x2, 0x2da, 0x2db, 
       0x3, 0x2, 0x2, 0x2, 0x2db, 0x2dd, 0x5, 0x92, 0x4a, 0x2, 0x2dc, 0x2d1, 
       0x3, 0x2, 0x2, 0x2, 0x2dc, 0x2d7, 0x3, 0x2, 0x2, 0x2, 0x2dd, 0x77, 
       0x3, 0x2, 0x2, 0x2, 0x2de, 0x2df, 0x7, 0x3e, 0x2, 0x2, 0x2df, 0x2e4, 
       0x5, 0x7a, 0x3e, 0x2, 0x2e0, 0x2e1, 0x7, 0x37, 0x2, 0x2, 0x2e1, 0x2e3, 
       0x5, 0x7a, 0x3e, 0x2, 0x2e2, 0x2e0, 0x3, 0x2, 0x2, 0x2, 0x2e3, 0x2e6, 
       0x3, 0x2, 0x2, 0x2, 0x2e4, 0x2e2, 0x3, 0x2, 0x2, 0x2, 0x2e4, 0x2e5, 
       0x3, 0x2, 0x2, 0x2, 0x2e5, 0x2e7, 0x3, 0x2, 0x2, 0x2, 0x2e6, 0x2e4, 
       0x3, 0x2, 0x2, 0x2, 0x2e7, 0x2e8, 0x7, 0x3f, 0x2, 0x2, 0x2e8, 0x79, 
       0x3, 0x2, 0x2, 0x2, 0x2e9, 0x2eb, 0x7, 0x34, 0x2, 0x2, 0x2ea, 0x2e9, 
       0x3, 0x2, 0x2, 0x2, 0x2ea, 0x2eb, 0x3, 0x2, 0x2, 0x2, 0x2eb, 0x2ec, 
       0x3, 0x2, 0x2, 0x2, 0x2ec, 0x2ed, 0x7, 0x42, 0x2, 0x2, 0x2ed, 0x7b, 
       0x3, 0x2, 0x2, 0x2, 0x2ee, 0x2f1, 0x7, 0x42, 0x2, 0x2, 0x2ef, 0x2f0, 
       0x7, 0x39, 0x2, 0x2, 0x2f0, 0x2f2, 0x5, 0x46, 0x24, 0x2, 0x2f1, 0x2ef, 
       0x3, 0x2, 0x2, 0x2, 0x2f1, 0x2f2, 0x3, 0x2, 0x2, 0x2, 0x2f2, 0x7d, 
       0x3, 0x2, 0x2, 0x2, 0x2f3, 0x2fc, 0x7, 0x3c, 0x2, 0x2, 0x2f4, 0x2f9, 
       0x5, 0x7c, 0x3f, 0x2, 0x2f5, 0x2f6, 0x7, 0x37, 0x2, 0x2, 0x2f6, 0x2f8, 
       0x5, 0x7c, 0x3f, 0x2, 0x2f7, 0x2f5, 0x3, 0x2, 0x2, 0x2, 0x2f8, 0x2fb, 
       0x3, 0x2, 0x2, 0x2, 0x2f9, 0x2f7, 0x3, 0x2, 0x2, 0x2, 0x2f9, 0x2fa, 
       0x3, 0x2, 0x2, 0x2, 0x2fa, 0x2fd, 0x3, 0x2, 0x2, 0x2, 0x2fb, 0x2f9, 
       0x3, 0x2, 0x2, 0x2, 0x2fc, 0x2f4, 0x3, 0x2, 0x2, 0x2, 0x2fc, 0x2fd, 
       0x3, 0x2, 0x2, 0x2, 0x2fd, 0x2fe, 0x3, 0x2, 0x2, 0x2, 0x2fe, 0x2ff, 
       0x7, 0x3d, 0x2, 0x2, 0x2ff, 0x7f, 0x3, 0x2, 0x2, 0x2, 0x300, 0x302, 
       0x7, 0xe, 0x2, 0x2, 0x301, 0x303, 0x5, 0x3e, 0x20, 0x2, 0x302, 0x301, 
       0x3, 0x2, 0x2, 0x2, 0x302, 0x303, 0x3, 0x2, 0x2, 0x2, 0x303, 0x305, 
       0x3, 0x2, 0x2, 0x2, 0x304, 0x306, 0x5, 0x78, 0x3d, 0x2, 0x305, 0x304, 
       0x3, 0x2, 0x2, 0x2, 0x305, 0x306, 0x3, 0x2, 0x2, 0x2, 0x306, 0x307, 
       0x3, 0x2, 0x2, 0x2, 0x307, 0x308, 0x5, 0x7e, 0x40, 0x2, 0x308, 0x309, 
       0x5, 0x92, 0x4a, 0x2, 0x309, 0x81, 0x3, 0x2, 0x2, 0x2, 0x30a, 0x30b, 
       0x7, 0x13, 0x2, 0x2, 0x30b, 0x30c, 0x5, 0x64, 0x33, 0x2, 0x30c, 0x30d, 
       0x7, 0x3a, 0x2, 0x2, 0x30d, 0x30f, 0x5, 0x84, 0x43, 0x2, 0x30e, 0x310, 
       0x7, 0x37, 0x2, 0x2, 0x30f, 0x30e, 0x3, 0x2, 0x2, 0x2, 0x30f, 0x310, 
       0x3, 0x2, 0x2, 0x2, 0x310, 0x311, 0x3, 0x2, 0x2, 0x2, 0x311, 0x312, 
       0x7, 0x3b, 0x2, 0x2, 0x312, 0x31c, 0x3, 0x2, 0x2, 0x2, 0x313, 0x314, 
       0x7, 0x13, 0x2, 0x2, 0x314, 0x315, 0x7, 0x3a, 0x2, 0x2, 0x315, 0x317, 
       0x5, 0x88, 0x45, 0x2, 0x316, 0x318, 0x7, 0x37, 0x2, 0x2, 0x317, 0x316, 
       0x3, 0x2, 0x2, 0x2, 0x317, 0x318, 0x3, 0x2, 0x2, 0x2, 0x318, 0x319, 
       0x3, 0x2, 0x2, 0x2, 0x319, 0x31a, 0x7, 0x3b, 0x2, 0x2, 0x31a, 0x31c, 
       0x3, 0x2, 0x2, 0x2, 0x31b, 0x30a, 0x3, 0x2, 0x2, 0x2, 0x31b, 0x313, 
       0x3, 0x2, 0x2, 0x2, 0x31c, 0x83, 0x3, 0x2, 0x2, 0x2, 0x31d, 0x322, 
       0x5, 0x86, 0x44, 0x2, 0x31e, 0x31f, 0x7, 0x37, 0x2, 0x2, 0x31f, 0x321, 
       0x5, 0x86, 0x44, 0x2, 0x320, 0x31e, 0x3, 0x2, 0x2, 0x2, 0x321, 0x324, 
       0x3, 0x2, 0x2, 0x2, 0x322, 0x320, 0x3, 0x2, 0x2, 0x2, 0x322, 0x323, 
       0x3, 0x2, 0x2, 0x2, 0x323, 0x85, 0x3, 0x2, 0x2, 0x2, 0x324, 0x322, 
       0x3, 0x2, 0x2, 0x2, 0x325, 0x327, 0x5, 0xbe, 0x60, 0x2, 0x326, 0x328, 
       0x5, 0x8c, 0x47, 0x2, 0x327, 0x326, 0x3, 0x2, 0x2, 0x2, 0x327, 0x328, 
       0x3, 0x2, 0x2, 0x2, 0x328, 0x329, 0x3, 0x2, 0x2, 0x2, 0x329, 0x32a, 
       0x7, 0x24, 0x2, 0x2, 0x32a, 0x32b, 0x5, 0x64, 0x33, 0x2, 0x32b, 0x87, 
       0x3, 0x2, 0x2, 0x2, 0x32c, 0x331, 0x5, 0x8a, 0x46, 0x2, 0x32d, 0x32e, 
       0x7, 0x37, 0x2, 0x2, 0x32e, 0x330, 0x5, 0x8a, 0x46, 0x2, 0x32f, 0x32d, 
       0x3, 0x2, 0x2, 0x2, 0x330, 0x333, 0x3, 0x2, 0x2, 0x2, 0x331, 0x32f, 
       0x3, 0x2, 0x2, 0x2, 0x331, 0x332, 0x3, 0x2, 0x2, 0x2, 0x332, 0x89, 
       0x3, 0x2, 0x2, 0x2, 0x333, 0x331, 0x3, 0x2, 0x2, 0x2, 0x334, 0x335, 
       0x5, 0x64, 0x33, 0x2, 0x335, 0x336, 0x7, 0x24, 0x2, 0x2, 0x336, 0x337, 
       0x5, 0x64, 0x33, 0x2, 0x337, 0x8b, 0x3, 0x2, 0x2, 0x2, 0x338, 0x33a, 
       0x7, 0x34, 0x2, 0x2, 0x339, 0x338, 0x3, 0x2, 0x2, 0x2, 0x339, 0x33a, 
       0x3, 0x2, 0x2, 0x2, 0x33a, 0x33b, 0x3, 0x2, 0x2, 0x2, 0x33b, 0x355, 
       0x7, 0x42, 0x2, 0x2, 0x33c, 0x33d, 0x7, 0x3c, 0x2, 0x2, 0x33d, 0x340, 
       0x5, 0x8c, 0x47, 0x2, 0x33e, 0x33f, 0x7, 0x37, 0x2, 0x2, 0x33f, 0x341, 
       0x5, 0x8c, 0x47, 0x2, 0x340, 0x33e, 0x3, 0x2, 0x2, 0x2, 0x341, 0x342, 
       0x3, 0x2, 0x2, 0x2, 0x342, 0x340, 0x3, 0x2, 0x2, 0x2, 0x342, 0x343, 
       0x3, 0x2, 0x2, 0x2, 0x343, 0x344, 0x3, 0x2, 0x2, 0x2, 0x344, 0x345, 
       0x7, 0x3d, 0x2, 0x2, 0x345, 0x355, 0x3, 0x2, 0x2, 0x2, 0x346, 0x347, 
       0x7, 0x3a, 0x2, 0x2, 0x347, 0x34c, 0x5, 0x8e, 0x48, 0x2, 0x348, 0x349, 
       0x7, 0x37, 0x2, 0x2, 0x349, 0x34b, 0x5, 0x8e, 0x48, 0x2, 0x34a, 0x348, 
       0x3, 0x2, 0x2, 0x2, 0x34b, 0x34e, 0x3, 0x2, 0x2, 0x2, 0x34c, 0x34a, 
       0x3, 0x2, 0x2, 0x2, 0x34c, 0x34d, 0x3, 0x2, 0x2, 0x2, 0x34d, 0x350, 
       0x3, 0x2, 0x2, 0x2, 0x34e, 0x34c, 0x3, 0x2, 0x2, 0x2, 0x34f, 0x351, 
       0x7, 0x37, 0x2, 0x2, 0x350, 0x34f, 0x3, 0x2, 0x2, 0x2, 0x350, 0x351, 
       0x3, 0x2, 0x2, 0x2, 0x351, 0x352, 0x3, 0x2, 0x2, 0x2, 0x352, 0x353, 
       0x7, 0x3b, 0x2, 0x2, 0x353, 0x355, 0x3, 0x2, 0x2, 0x2, 0x354, 0x339, 
       0x3, 0x2, 0x2, 0x2, 0x354, 0x33c, 0x3, 0x2, 0x2, 0x2, 0x354, 0x346, 
       0x3, 0x2, 0x2, 0x2, 0x355, 0x8d, 0x3, 0x2, 0x2, 0x2, 0x356, 0x357, 
       0x7, 0x42, 0x2, 0x2, 0x357, 0x358, 0x7, 0x39, 0x2, 0x2, 0x358, 0x35e, 
       0x5, 0x8c, 0x47, 0x2, 0x359, 0x35b, 0x7, 0x34, 0x2, 0x2, 0x35a, 0x359, 
       0x3, 0x2, 0x2, 0x2, 0x35a, 0x35b, 0x3, 0x2, 0x2, 0x2, 0x35b, 0x35c, 
       0x3, 0x2, 0x2, 0x2, 0x35c, 0x35e, 0x7, 0x42, 0x2, 0x2, 0x35d, 0x356, 
       0x3, 0x2, 0x2, 0x2, 0x35d, 0x35a, 0x3, 0x2, 0x2, 0x2, 0x35e, 0x8f, 
       0x3, 0x2, 0x2, 0x2, 0x35f, 0x360, 0x7, 0x15, 0x2, 0x2, 0x360, 0x361, 
       0x7, 0x42, 0x2, 0x2, 0x361, 0x362, 0x7, 0x39, 0x2, 0x2, 0x362, 0x363, 
       0x7, 0x42, 0x2, 0x2, 0x363, 0x36e, 0x5, 0x92, 0x4a, 0x2, 0x364, 0x365, 
       0x7, 0x16, 0x2, 0x2, 0x365, 0x366, 0x7, 0x15, 0x2, 0x2, 0x366, 0x367, 
       0x7, 0x42, 0x2, 0x2, 0x367, 0x368, 0x7, 0x39, 0x2, 0x2, 0x368, 0x36a, 
       0x7, 0x42, 0x2, 0x2, 0x369, 0x36b, 0x5, 0x78, 0x3d, 0x2, 0x36a, 0x369, 
       0x3, 0x2, 0x2, 0x2, 0x36a, 0x36b, 0x3, 0x2, 0x2, 0x2, 0x36b, 0x36c, 
       0x3, 0x2, 0x2, 0x2, 0x36c, 0x36e, 0x5, 0x92, 0x4a, 0x2, 0x36d, 0x35f, 
       0x3, 0x2, 0x2, 0x2, 0x36d, 0x364, 0x3, 0x2, 0x2, 0x2, 0x36e, 0x91, 
       0x3, 0x2, 0x2, 0x2, 0x36f, 0x370, 0x7, 0x3a, 0x2, 0x2, 0x370, 0x371, 
       0x5, 0x94, 0x4b, 0x2, 0x371, 0x372, 0x7, 0x3b, 0x2, 0x2, 0x372, 0x93, 
       0x3, 0x2, 0x2, 0x2, 0x373, 0x375, 0x5, 0x96, 0x4c, 0x2, 0x374, 0x376, 
       0x5, 0x66, 0x34, 0x2, 0x375, 0x374, 0x3, 0x2, 0x2, 0x2, 0x375, 0x376, 
       0x3, 0x2, 0x2, 0x2, 0x376, 0x379, 0x3, 0x2, 0x2, 0x2, 0x377, 0x379, 
       0x5, 0x66, 0x34, 0x2, 0x378, 0x373, 0x3, 0x2, 0x2, 0x2, 0x378, 0x377, 
       0x3, 0x2, 0x2, 0x2, 0x379, 0x95, 0x3, 0x2, 0x2, 0x2, 0x37a, 0x37c, 
       0x5, 0x98, 0x4d, 0x2, 0x37b, 0x37a, 0x3, 0x2, 0x2, 0x2, 0x37c, 0x37d, 
       0x3, 0x2, 0x2, 0x2, 0x37d, 0x37b, 0x3, 0x2, 0x2, 0x2, 0x37d, 0x37e, 
       0x3, 0x2, 0x2, 0x2, 0x37e, 0x97, 0x3, 0x2, 0x2, 0x2, 0x37f, 0x382, 
       0x5, 0x9a, 0x4e, 0x2, 0x380, 0x382, 0x5, 0x9c, 0x4f, 0x2, 0x381, 
       0x37f, 0x3, 0x2, 0x2, 0x2, 0x381, 0x380, 0x3, 0x2, 0x2, 0x2, 0x382, 
       0x99, 0x3, 0x2, 0x2, 0x2, 0x383, 0x384, 0x7, 0x18, 0x2, 0x2, 0x384, 
       0x387, 0x5, 0x8c, 0x47, 0x2, 0x385, 0x386, 0x7, 0x39, 0x2, 0x2, 0x386, 
       0x388, 0x5, 0x46, 0x24, 0x2, 0x387, 0x385, 0x3, 0x2, 0x2, 0x2, 0x387, 
       0x388, 0x3, 0x2, 0x2, 0x2, 0x388, 0x389, 0x3, 0x2, 0x2, 0x2, 0x389, 
       0x38a, 0x7, 0x36, 0x2, 0x2, 0x38a, 0x38b, 0x5, 0x64, 0x33, 0x2, 0x38b, 
       0x38c, 0x7, 0x38, 0x2, 0x2, 0x38c, 0x9b, 0x3, 0x2, 0x2, 0x2, 0x38d, 
       0x38e, 0x5, 0x66, 0x34, 0x2, 0x38e, 0x38f, 0x7, 0x38, 0x2, 0x2, 0x38f, 
       0x395, 0x3, 0x2, 0x2, 0x2, 0x390, 0x392, 0x5, 0x68, 0x35, 0x2, 0x391, 
       0x393, 0x7, 0x38, 0x2, 0x2, 0x392, 0x391, 0x3, 0x2, 0x2, 0x2, 0x392, 
       0x393, 0x3, 0x2, 0x2, 0x2, 0x393, 0x395, 0x3, 0x2, 0x2, 0x2, 0x394, 
       0x38d, 0x3, 0x2, 0x2, 0x2, 0x394, 0x390, 0x3, 0x2, 0x2, 0x2, 0x395, 
       0x9d, 0x3, 0x2, 0x2, 0x2, 0x396, 0x397, 0x8, 0x50, 0x1, 0x2, 0x397, 
       0x39e, 0x5, 0xa0, 0x51, 0x2, 0x398, 0x39a, 0x9, 0x4, 0x2, 0x2, 0x399, 
       0x39b, 0x5, 0xa4, 0x53, 0x2, 0x39a, 0x399, 0x3, 0x2, 0x2, 0x2, 0x39a, 
       0x39b, 0x3, 0x2, 0x2, 0x2, 0x39b, 0x39c, 0x3, 0x2, 0x2, 0x2, 0x39c, 
       0x39e, 0x5, 0x9e, 0x50, 0xa, 0x39d, 0x396, 0x3, 0x2, 0x2, 0x2, 0x39d, 
       0x398, 0x3, 0x2, 0x2, 0x2, 0x39e, 0x3c5, 0x3, 0x2, 0x2, 0x2, 0x39f, 
       0x3a0, 0xc, 0x9, 0x2, 0x2, 0x3a0, 0x3a2, 0x9, 0x5, 0x2, 0x2, 0x3a1, 
       0x3a3, 0x5, 0xa4, 0x53, 0x2, 0x3a2, 0x3a1, 0x3, 0x2, 0x2, 0x2, 0x3a2, 
       0x3a3, 0x3, 0x2, 0x2, 0x2, 0x3a3, 0x3a4, 0x3, 0x2, 0x2, 0x2, 0x3a4, 
       0x3c4, 0x5, 0x9e, 0x50, 0xa, 0x3a5, 0x3a6, 0xc, 0x8, 0x2, 0x2, 0x3a6, 
       0x3a8, 0x9, 0x6, 0x2, 0x2, 0x3a7, 0x3a9, 0x5, 0xa4, 0x53, 0x2, 0x3a8, 
       0x3a7, 0x3, 0x2, 0x2, 0x2, 0x3a8, 0x3a9, 0x3, 0x2, 0x2, 0x2, 0x3a9, 
       0x3aa, 0x3, 0x2, 0x2, 0x2, 0x3aa, 0x3c4, 0x5, 0x9e, 0x50, 0x9, 0x3ab, 
       0x3ac, 0xc, 0x7, 0x2, 0x2, 0x3ac, 0x3ae, 0x9, 0x7, 0x2, 0x2, 0x3ad, 
       0x3af, 0x5, 0xa4, 0x53, 0x2, 0x3ae, 0x3ad, 0x3, 0x2, 0x2, 0x2, 0x3ae, 
       0x3af, 0x3, 0x2, 0x2, 0x2, 0x3af, 0x3b0, 0x3, 0x2, 0x2, 0x2, 0x3b0, 
       0x3c4, 0x5, 0x9e, 0x50, 0x8, 0x3b1, 0x3b2, 0xc, 0x6, 0x2, 0x2, 0x3b2, 
       0x3b4, 0x9, 0x8, 0x2, 0x2, 0x3b3, 0x3b5, 0x5, 0xa4, 0x53, 0x2, 0x3b4, 
       0x3b3, 0x3, 0x2, 0x2, 0x2, 0x3b4, 0x3b5, 0x3, 0x2, 0x2, 0x2, 0x3b5, 
       0x3b6, 0x3, 0x2, 0x2, 0x2, 0x3b6, 0x3c4, 0x5, 0x9e, 0x50, 0x7, 0x3b7, 
       0x3b8, 0xc, 0x4, 0x2, 0x2, 0x3b8, 0x3b9, 0x7, 0x27, 0x2, 0x2, 0x3b9, 
       0x3c4, 0x5, 0x9e, 0x50, 0x5, 0x3ba, 0x3bb, 0xc, 0x3, 0x2, 0x2, 0x3bb, 
       0x3bc, 0x7, 0x26, 0x2, 0x2, 0x3bc, 0x3c4, 0x5, 0x9e, 0x50, 0x4, 0x3bd, 
       0x3be, 0xc, 0x5, 0x2, 0x2, 0x3be, 0x3bf, 0x7, 0x14, 0x2, 0x2, 0x3bf, 
       0x3c1, 0x5, 0xbe, 0x60, 0x2, 0x3c0, 0x3c2, 0x5, 0x8c, 0x47, 0x2, 
       0x3c1, 0x3c0, 0x3, 0x2, 0x2, 0x2, 0x3c1, 0x3c2, 0x3, 0x2, 0x2, 0x2, 
       0x3c2, 0x3c4, 0x3, 0x2, 0x2, 0x2, 0x3c3, 0x39f, 0x3, 0x2, 0x2, 0x2, 
       0x3c3, 0x3a5, 0x3, 0x2, 0x2, 0x2, 0x3c3, 0x3ab, 0x3, 0x2, 0x2, 0x2, 
       0x3c3, 0x3b1, 0x3, 0x2, 0x2, 0x2, 0x3c3, 0x3b7, 0x3, 0x2, 0x2, 0x2, 
       0x3c3, 0x3ba, 0x3, 0x2, 0x2, 0x2, 0x3c3, 0x3bd, 0x3, 0x2, 0x2, 0x2, 
       0x3c4, 0x3c7, 0x3, 0x2, 0x2, 0x2, 0x3c5, 0x3c3, 0x3, 0x2, 0x2, 0x2, 
       0x3c5, 0x3c6, 0x3, 0x2, 0x2, 0x2, 0x3c6, 0x9f, 0x3, 0x2, 0x2, 0x2, 
       0x3c7, 0x3c5, 0x3, 0x2, 0x2, 0x2, 0x3c8, 0x3c9, 0x8, 0x51, 0x1, 0x2, 
       0x3c9, 0x3ca, 0x5, 0xa2, 0x52, 0x2, 0x3ca, 0x3d1, 0x3, 0x2, 0x2, 
       0x2, 0x3cb, 0x3cc, 0xc, 0x5, 0x2, 0x2, 0x3cc, 0x3d0, 0x5, 0xa6, 0x54, 
       0x2, 0x3cd, 0x3ce, 0xc, 0x4, 0x2, 0x2, 0x3ce, 0x3d0, 0x7, 0x41, 0x2, 
       0x2, 0x3cf, 0x3cb, 0x3, 0x2, 0x2, 0x2, 0x3cf, 0x3cd, 0x3, 0x2, 0x2, 
       0x2, 0x3d0, 0x3d3, 0x3, 0x2, 0x2, 0x2, 0x3d1, 0x3cf, 0x3, 0x2, 0x2, 
       0x2, 0x3d1, 0x3d2, 0x3, 0x2, 0x2, 0x2, 0x3d2, 0xa1, 0x3, 0x2, 0x2, 
       0x2, 0x3d3, 0x3d1, 0x3, 0x2, 0x2, 0x2, 0x3d4, 0x3d5, 0x5, 0xa8, 0x55, 
       0x2, 0x3d5, 0x3d6, 0x5, 0xa4, 0x53, 0x2, 0x3d6, 0x3d9, 0x3, 0x2, 
       0x2, 0x2, 0x3d7, 0x3d9, 0x5, 0xa8, 0x55, 0x2, 0x3d8, 0x3d4, 0x3, 
       0x2, 0x2, 0x2, 0x3d8, 0x3d7, 0x3, 0x2, 0x2, 0x2, 0x3d9, 0xa3, 0x3, 
       0x2, 0x2, 0x2, 0x3da, 0x3db, 0x7, 0x3e, 0x2, 0x2, 0x3db, 0x3e0, 0x5, 
       0x46, 0x24, 0x2, 0x3dc, 0x3dd, 0x7, 0x37, 0x2, 0x2, 0x3dd, 0x3df, 
       0x5, 0x46, 0x24, 0x2, 0x3de, 0x3dc, 0x3, 0x2, 0x2, 0x2, 0x3df, 0x3e2, 
       0x3, 0x2, 0x2, 0x2, 0x3e0, 0x3de, 0x3, 0x2, 0x2, 0x2, 0x3e0, 0x3e1, 
       0x3, 0x2, 0x2, 0x2, 0x3e1, 0x3e3, 0x3, 0x2, 0x2, 0x2, 0x3e2, 0x3e0, 
       0x3, 0x2, 0x2, 0x2, 0x3e3, 0x3e4, 0x7, 0x3f, 0x2, 0x2, 0x3e4, 0xa5, 
       0x3, 0x2, 0x2, 0x2, 0x3e5, 0x3e6, 0x7, 0x34, 0x2, 0x2, 0x3e6, 0x3eb, 
       0x5, 0xaa, 0x56, 0x2, 0x3e7, 0x3eb, 0x5, 0xaa, 0x56, 0x2, 0x3e8, 
       0x3eb, 0x7, 0x43, 0x2, 0x2, 0x3e9, 0x3eb, 0x7, 0x44, 0x2, 0x2, 0x3ea, 
       0x3e5, 0x3, 0x2, 0x2, 0x2, 0x3ea, 0x3e7, 0x3, 0x2, 0x2, 0x2, 0x3ea, 
       0x3e8, 0x3, 0x2, 0x2, 0x2, 0x3ea, 0x3e9, 0x3, 0x2, 0x2, 0x2, 0x3eb, 
       0xa7, 0x3, 0x2, 0x2, 0x2, 0x3ec, 0x3ed, 0x7, 0x30, 0x2, 0x2, 0x3ed, 
       0x3f0, 0x5, 0xa8, 0x55, 0x2, 0x3ee, 0x3f0, 0x5, 0xa6, 0x54, 0x2, 
       0x3ef, 0x3ec, 0x3, 0x2, 0x2, 0x2, 0x3ef, 0x3ee, 0x3, 0x2, 0x2, 0x2, 
       0x3f0, 0xa9, 0x3, 0x2, 0x2, 0x2, 0x3f1, 0x3f2, 0x8, 0x56, 0x1, 0x2, 
       0x3f2, 0x3f3, 0x5, 0xac, 0x57, 0x2, 0x3f3, 0x3fc, 0x3, 0x2, 0x2, 
       0x2, 0x3f4, 0x3f5, 0xc, 0x5, 0x2, 0x2, 0x3f5, 0x3f6, 0x7, 0x35, 0x2, 
       0x2, 0x3f6, 0x3fb, 0x7, 0x43, 0x2, 0x2, 0x3f7, 0x3f8, 0xc, 0x4, 0x2, 
       0x2, 0x3f8, 0x3f9, 0x7, 0x35, 0x2, 0x2, 0x3f9, 0x3fb, 0x7, 0x42, 
       0x2, 0x2, 0x3fa, 0x3f4, 0x3, 0x2, 0x2, 0x2, 0x3fa, 0x3f7, 0x3, 0x2, 
       0x2, 0x2, 0x3fb, 0x3fe, 0x3, 0x2, 0x2, 0x2, 0x3fc, 0x3fa, 0x3, 0x2, 
       0x2, 0x2, 0x3fc, 0x3fd, 0x3, 0x2, 0x2, 0x2, 0x3fd, 0xab, 0x3, 0x2, 
       0x2, 0x2, 0x3fe, 0x3fc, 0x3, 0x2, 0x2, 0x2, 0x3ff, 0x406, 0x5, 0xb0, 
       0x59, 0x2, 0x400, 0x406, 0x7, 0x45, 0x2, 0x2, 0x401, 0x406, 0x7, 
       0x46, 0x2, 0x2, 0x402, 0x406, 0x5, 0xb2, 0x5a, 0x2, 0x403, 0x406, 
       0x5, 0xae, 0x58, 0x2, 0x404, 0x406, 0x5, 0xbc, 0x5f, 0x2, 0x405, 
       0x3ff, 0x3, 0x2, 0x2, 0x2, 0x405, 0x400, 0x3, 0x2, 0x2, 0x2, 0x405, 
       0x401, 0x3, 0x2, 0x2, 0x2, 0x405, 0x402, 0x3, 0x2, 0x2, 0x2, 0x405, 
       0x403, 0x3, 0x2, 0x2, 0x2, 0x405, 0x404, 0x3, 0x2, 0x2, 0x2, 0x406, 
       0xad, 0x3, 0x2, 0x2, 0x2, 0x407, 0x410, 0x7, 0x3c, 0x2, 0x2, 0x408, 
       0x40d, 0x5, 0x64, 0x33, 0x2, 0x409, 0x40a, 0x7, 0x37, 0x2, 0x2, 0x40a, 
       0x40c, 0x5, 0x64, 0x33, 0x2, 0x40b, 0x409, 0x3, 0x2, 0x2, 0x2, 0x40c, 
       0x40f, 0x3, 0x2, 0x2, 0x2, 0x40d, 0x40b, 0x3, 0x2, 0x2, 0x2, 0x40d, 
       0x40e, 0x3, 0x2, 0x2, 0x2, 0x40e, 0x411, 0x3, 0x2, 0x2, 0x2, 0x40f, 
       0x40d, 0x3, 0x2, 0x2, 0x2, 0x410, 0x408, 0x3, 0x2, 0x2, 0x2, 0x410, 
       0x411, 0x3, 0x2, 0x2, 0x2, 0x411, 0x412, 0x3, 0x2, 0x2, 0x2, 0x412, 
       0x413, 0x7, 0x3d, 0x2, 0x2, 0x413, 0xaf, 0x3, 0x2, 0x2, 0x2, 0x414, 
       0x415, 0x7, 0x12, 0x2, 0x2, 0x415, 0x416, 0x7, 0x3a, 0x2, 0x2, 0x416, 
       0x417, 0x5, 0x46, 0x24, 0x2, 0x417, 0x418, 0x5, 0xb6, 0x5c, 0x2, 
       0x418, 0x419, 0x7, 0x3b, 0x2, 0x2, 0x419, 0xb1, 0x3, 0x2, 0x2, 0x2, 
       0x41a, 0x41c, 0x7, 0x11, 0x2, 0x2, 0x41b, 0x41d, 0x5, 0x46, 0x24, 
       0x2, 0x41c, 0x41b, 0x3, 0x2, 0x2, 0x2, 0x41c, 0x41d, 0x3, 0x2, 0x2, 
       0x2, 0x41d, 0x41e, 0x3, 0x2, 0x2, 0x2, 0x41e, 0x423, 0x7, 0x3a, 0x2, 
       0x2, 0x41f, 0x421, 0x5, 0xb4, 0x5b, 0x2, 0x420, 0x422, 0x7, 0x37, 
       0x2, 0x2, 0x421, 0x420, 0x3, 0x2, 0x2, 0x2, 0x421, 0x422, 0x3, 0x2, 
       0x2, 0x2, 0x422, 0x424, 0x3, 0x2, 0x2, 0x2, 0x423, 0x41f, 0x3, 0x2, 
       0x2, 0x2, 0x423, 0x424, 0x3, 0x2, 0x2, 0x2, 0x424, 0x425, 0x3, 0x2, 
       0x2, 0x2, 0x425, 0x426, 0x7, 0x3b, 0x2, 0x2, 0x426, 0xb3, 0x3, 0x2, 
       0x2, 0x2, 0x427, 0x42c, 0x5, 0xb6, 0x5c, 0x2, 0x428, 0x429, 0x7, 
       0x37, 0x2, 0x2, 0x429, 0x42b, 0x5, 0xb6, 0x5c, 0x2, 0x42a, 0x428, 
       0x3, 0x2, 0x2, 0x2, 0x42b, 0x42e, 0x3, 0x2, 0x2, 0x2, 0x42c, 0x42a, 
       0x3, 0x2, 0x2, 0x2, 0x42c, 0x42d, 0x3, 0x2, 0x2, 0x2, 0x42d, 0xb5, 
       0x3, 0x2, 0x2, 0x2, 0x42e, 0x42c, 0x3, 0x2, 0x2, 0x2, 0x42f, 0x430, 
       0x5, 0xbe, 0x60, 0x2, 0x430, 0x431, 0x7, 0x36, 0x2, 0x2, 0x431, 0x432, 
       0x5, 0x64, 0x33, 0x2, 0x432, 0x437, 0x3, 0x2, 0x2, 0x2, 0x433, 0x434, 
       0x7, 0x43, 0x2, 0x2, 0x434, 0x435, 0x7, 0x36, 0x2, 0x2, 0x435, 0x437, 
       0x5, 0x64, 0x33, 0x2, 0x436, 0x42f, 0x3, 0x2, 0x2, 0x2, 0x436, 0x433, 
       0x3, 0x2, 0x2, 0x2, 0x437, 0xb7, 0x3, 0x2, 0x2, 0x2, 0x438, 0x439, 
       0x7, 0x3c, 0x2, 0x2, 0x439, 0x43f, 0x7, 0x3d, 0x2, 0x2, 0x43a, 0x43b, 
       0x7, 0x3c, 0x2, 0x2, 0x43b, 0x43c, 0x5, 0xba, 0x5e, 0x2, 0x43c, 0x43d, 
       0x7, 0x3d, 0x2, 0x2, 0x43d, 0x43f, 0x3, 0x2, 0x2, 0x2, 0x43e, 0x438, 
       0x3, 0x2, 0x2, 0x2, 0x43e, 0x43a, 0x3, 0x2, 0x2, 0x2, 0x43f, 0xb9, 
       0x3, 0x2, 0x2, 0x2, 0x440, 0x443, 0x5, 0x64, 0x33, 0x2, 0x441, 0x442, 
       0x7, 0x37, 0x2, 0x2, 0x442, 0x444, 0x5, 0x64, 0x33, 0x2, 0x443, 0x441, 
       0x3, 0x2, 0x2, 0x2, 0x444, 0x445, 0x3, 0x2, 0x2, 0x2, 0x445, 0x443, 
       0x3, 0x2, 0x2, 0x2, 0x445, 0x446, 0x3, 0x2, 0x2, 0x2, 0x446, 0xbb, 
       0x3, 0x2, 0x2, 0x2, 0x447, 0x448, 0x5, 0xbe, 0x60, 0x2, 0x448, 0xbd, 
       0x3, 0x2, 0x2, 0x2, 0x449, 0x44e, 0x5, 0xc0, 0x61, 0x2, 0x44a, 0x44b, 
       0x7, 0x3c, 0x2, 0x2, 0x44b, 0x44c, 0x9, 0x9, 0x2, 0x2, 0x44c, 0x44e, 
       0x7, 0x3d, 0x2, 0x2, 0x44d, 0x449, 0x3, 0x2, 0x2, 0x2, 0x44d, 0x44a, 
       0x3, 0x2, 0x2, 0x2, 0x44e, 0xbf, 0x3, 0x2, 0x2, 0x2, 0x44f, 0x454, 
       0x7, 0x42, 0x2, 0x2, 0x450, 0x451, 0x7, 0x22, 0x2, 0x2, 0x451, 0x453, 
       0x7, 0x42, 0x2, 0x2, 0x452, 0x450, 0x3, 0x2, 0x2, 0x2, 0x453, 0x456, 
       0x3, 0x2, 0x2, 0x2, 0x454, 0x452, 0x3, 0x2, 0x2, 0x2, 0x454, 0x455, 
       0x3, 0x2, 0x2, 0x2, 0x455, 0xc1, 0x3, 0x2, 0x2, 0x2, 0x456, 0x454, 
       0x3, 0x2, 0x2, 0x2, 0x89, 0xc4, 0xc7, 0xca, 0xcd, 0xd3, 0xd6, 0xd9, 
       0xdc, 0xe0, 0xe3, 0xf5, 0x103, 0x10a, 0x113, 0x11c, 0x125, 0x12d, 
       0x139, 0x140, 0x147, 0x14c, 0x156, 0x15a, 0x163, 0x16a, 0x171, 0x176, 
       0x17b, 0x184, 0x18a, 0x192, 0x198, 0x1a0, 0x1a8, 0x1b1, 0x1b8, 0x1bf, 
       0x1c4, 0x1cb, 0x1d0, 0x1dd, 0x1e0, 0x1eb, 0x1ef, 0x1f4, 0x1fd, 0x201, 
       0x209, 0x211, 0x21b, 0x225, 0x22a, 0x22f, 0x238, 0x243, 0x248, 0x251, 
       0x254, 0x25c, 0x25e, 0x267, 0x274, 0x277, 0x27f, 0x281, 0x28a, 0x28f, 
       0x293, 0x29a, 0x2a2, 0x2a9, 0x2b6, 0x2ba, 0x2cd, 0x2cf, 0x2d9, 0x2dc, 
       0x2e4, 0x2ea, 0x2f1, 0x2f9, 0x2fc, 0x302, 0x305, 0x30f, 0x317, 0x31b, 
       0x322, 0x327, 0x331, 0x339, 0x342, 0x34c, 0x350, 0x354, 0x35a, 0x35d, 
       0x36a, 0x36d, 0x375, 0x378, 0x37d, 0x381, 0x387, 0x392, 0x394, 0x39a, 
       0x39d, 0x3a2, 0x3a8, 0x3ae, 0x3b4, 0x3c1, 0x3c3, 0x3c5, 0x3cf, 0x3d1, 
       0x3d8, 0x3e0, 0x3ea, 0x3ef, 0x3fa, 0x3fc, 0x405, 0x40d, 0x410, 0x41c, 
       0x421, 0x423, 0x42c, 0x436, 0x43e, 0x445, 0x44d, 0x454, 
  };

  _serializedATN.insert(_serializedATN.end(), serializedATNSegment0,
    serializedATNSegment0 + sizeof(serializedATNSegment0) / sizeof(serializedATNSegment0[0]));


  atn::ATNDeserializer deserializer;
  _atn = deserializer.deserialize(_serializedATN);

  size_t count = _atn.getNumberOfDecisions();
  _decisionToDFA.reserve(count);
  for (size_t i = 0; i < count; i++) { 
    _decisionToDFA.emplace_back(_atn.getDecisionState(i), i);
  }
}

bapelParser::Initializer bapelParser::_init;
