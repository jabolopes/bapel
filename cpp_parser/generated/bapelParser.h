
// Generated from bapel.g4 by ANTLR 4.9.2

#pragma once


#include "antlr4-runtime.h"




class  bapelParser : public antlr4::Parser {
public:
  enum {
    WORKSPACE = 1, PACKAGES = 2, PREFIX = 3, MODULE = 4, IMPLEMENTS = 5, 
    IMPORTS = 6, IMPLS = 7, FLAGS = 8, IN = 9, PUB = 10, DECL = 11, FN = 12, 
    TYPE = 13, FORALL = 14, STRUCT = 15, VARIANT = 16, MATCH = 17, IS = 18, 
    REGION = 19, SYNC = 20, SCOPE = 21, LET = 22, RETURN = 23, IF = 24, 
    ELSE = 25, FOR = 26, BREAK = 27, CONTINUE = 28, TRAIT = 29, IMPL = 30, 
    EXTERN = 31, DOUBLE_COLON = 32, ARROW = 33, FAT_ARROW = 34, LARROW = 35, 
    OR = 36, AND = 37, NE = 38, EQ = 39, GE = 40, LE = 41, GT = 42, LT = 43, 
    PLUS = 44, MINUS = 45, MUL = 46, DIV = 47, MOD = 48, NOT = 49, AMP = 50, 
    DOT = 51, ASSIGN = 52, COMMA = 53, SEMI = 54, COLON = 55, LBRACE = 56, 
    RBRACE = 57, LPAREN = 58, RPAREN = 59, LBRACKET = 60, RBRACKET = 61, 
    SINGLE_QUOTE = 62, QUESTION = 63, IDENTIFIER = 64, INT_LITERAL = 65, 
    FLOAT_LITERAL = 66, RUNE_LITERAL = 67, STRING_LITERAL = 68, RAW_STRING_LITERAL = 69, 
    UNTERMINATED_RUNE_LITERAL = 70, UNTERMINATED_STRING_LITERAL = 71, UNTERMINATED_RAW_STRING_LITERAL = 72, 
    UNTERMINATED_BLOCK_COMMENT = 73, WS = 74, LINE_COMMENT = 75, BLOCK_COMMENT = 76
  };

  enum {
    RuleSourceFile = 0, RuleModuleHeader = 1, RuleImplementsHeader = 2, 
    RuleWorkspace = 3, RulePackagesSection = 4, RulePackageRule = 5, RuleImportsSection = 6, 
    RuleImplsSection = 7, RuleFlagsSection = 8, RuleModuleID = 9, RuleFilename = 10, 
    RuleSources = 11, RuleSource = 12, RuleExternBlock = 13, RuleExternItem = 14, 
    RuleExternImplBlock = 15, RuleExternMethod = 16, RuleScopeBlock = 17, 
    RuleTraitDecl = 18, RuleTraitMethod = 19, RuleImplBlock = 20, RuleDeclNoExport = 21, 
    RuleFunctionNoExport = 22, RuleFunctionArgs = 23, RuleArg = 24, RuleDecl = 25, 
    RuleUnexportedDecl = 26, RuleDeclNoTerm = 27, RuleTermDecl = 28, RuleTypeDecl = 29, 
    RuleTypeAbstraction = 30, RuleBoundedTvar = 31, RuleTvar = 32, RuleTraitBound = 33, 
    RuleType_ = 34, RuleForallType = 35, RuleFunctionType = 36, RulePtrType = 37, 
    RuleAppType = 38, RulePrimaryType = 39, RuleRegionPtrType = 40, RuleArrayType = 41, 
    RuleStructType = 42, RuleFields = 43, RuleField = 44, RuleTupleType = 45, 
    RuleVariantType = 46, RuleTags = 47, RuleTag = 48, RuleExpression = 49, 
    RuleExpressionWithoutBlock = 50, RuleExpressionWithBlock = 51, RuleAssignLhs = 52, 
    RuleAssignTerm = 53, RuleReturnTerm = 54, RuleBreakTerm = 55, RuleContinueTerm = 56, 
    RuleIfTerm = 57, RuleForTerm = 58, RuleCaptureList = 59, RuleCaptureItem = 60, 
    RuleLambdaArg = 61, RuleLambdaArgs = 62, RuleLambdaTerm = 63, RuleMatchTerm = 64, 
    RuleMatchArms = 65, RuleMatchArm = 66, RuleCondMatchArms = 67, RuleCondMatchArm = 68, 
    RulePattern = 69, RuleStructPatField = 70, RuleRegionTerm = 71, RuleBlockExpr = 72, 
    RuleBlockStatements = 73, RuleStatements = 74, RuleStatement = 75, RuleLetStatement = 76, 
    RuleExpressionStatement = 77, RuleOperatorExpr = 78, RuleApplicativeExpr = 79, 
    RuleTypeApplicativeExpr = 80, RuleTypeApplicativeArgs = 81, RuleBasePrimaryExpr = 82, 
    RulePrimaryExpr = 83, RuleProjectionExpr = 84, RuleDerefExpr = 85, RuleParenExpr = 86, 
    RuleInjectionExpr = 87, RuleStructExpr = 88, RuleLabelValues = 89, RuleLabelValue = 90, 
    RuleTupleExpr = 91, RuleTupleExprArgs = 92, RuleVarExpr = 93, RuleId = 94, 
    RuleIdTokens = 95
  };

  explicit bapelParser(antlr4::TokenStream *input);
  ~bapelParser();

  virtual std::string getGrammarFileName() const override;
  virtual const antlr4::atn::ATN& getATN() const override { return _atn; };
  virtual const std::vector<std::string>& getTokenNames() const override { return _tokenNames; }; // deprecated: use vocabulary instead.
  virtual const std::vector<std::string>& getRuleNames() const override;
  virtual antlr4::dfa::Vocabulary& getVocabulary() const override;


  class SourceFileContext;
  class ModuleHeaderContext;
  class ImplementsHeaderContext;
  class WorkspaceContext;
  class PackagesSectionContext;
  class PackageRuleContext;
  class ImportsSectionContext;
  class ImplsSectionContext;
  class FlagsSectionContext;
  class ModuleIDContext;
  class FilenameContext;
  class SourcesContext;
  class SourceContext;
  class ExternBlockContext;
  class ExternItemContext;
  class ExternImplBlockContext;
  class ExternMethodContext;
  class ScopeBlockContext;
  class TraitDeclContext;
  class TraitMethodContext;
  class ImplBlockContext;
  class DeclNoExportContext;
  class FunctionNoExportContext;
  class FunctionArgsContext;
  class ArgContext;
  class DeclContext;
  class UnexportedDeclContext;
  class DeclNoTermContext;
  class TermDeclContext;
  class TypeDeclContext;
  class TypeAbstractionContext;
  class BoundedTvarContext;
  class TvarContext;
  class TraitBoundContext;
  class Type_Context;
  class ForallTypeContext;
  class FunctionTypeContext;
  class PtrTypeContext;
  class AppTypeContext;
  class PrimaryTypeContext;
  class RegionPtrTypeContext;
  class ArrayTypeContext;
  class StructTypeContext;
  class FieldsContext;
  class FieldContext;
  class TupleTypeContext;
  class VariantTypeContext;
  class TagsContext;
  class TagContext;
  class ExpressionContext;
  class ExpressionWithoutBlockContext;
  class ExpressionWithBlockContext;
  class AssignLhsContext;
  class AssignTermContext;
  class ReturnTermContext;
  class BreakTermContext;
  class ContinueTermContext;
  class IfTermContext;
  class ForTermContext;
  class CaptureListContext;
  class CaptureItemContext;
  class LambdaArgContext;
  class LambdaArgsContext;
  class LambdaTermContext;
  class MatchTermContext;
  class MatchArmsContext;
  class MatchArmContext;
  class CondMatchArmsContext;
  class CondMatchArmContext;
  class PatternContext;
  class StructPatFieldContext;
  class RegionTermContext;
  class BlockExprContext;
  class BlockStatementsContext;
  class StatementsContext;
  class StatementContext;
  class LetStatementContext;
  class ExpressionStatementContext;
  class OperatorExprContext;
  class ApplicativeExprContext;
  class TypeApplicativeExprContext;
  class TypeApplicativeArgsContext;
  class BasePrimaryExprContext;
  class PrimaryExprContext;
  class ProjectionExprContext;
  class DerefExprContext;
  class ParenExprContext;
  class InjectionExprContext;
  class StructExprContext;
  class LabelValuesContext;
  class LabelValueContext;
  class TupleExprContext;
  class TupleExprArgsContext;
  class VarExprContext;
  class IdContext;
  class IdTokensContext; 

  class  SourceFileContext : public antlr4::ParserRuleContext {
  public:
    SourceFileContext(antlr4::ParserRuleContext *parent, size_t invokingState);
   
    SourceFileContext() = default;
    void copyFrom(SourceFileContext *context);
    using antlr4::ParserRuleContext::copyFrom;

    virtual size_t getRuleIndex() const override;

   
  };

  class  ImplSourceFileContext : public SourceFileContext {
  public:
    ImplSourceFileContext(SourceFileContext *ctx);

    ImplementsHeaderContext *implementsHeader();
    antlr4::tree::TerminalNode *EOF();
    ImportsSectionContext *importsSection();
    ImplsSectionContext *implsSection();
    FlagsSectionContext *flagsSection();
    SourcesContext *sources();

    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
  };

  class  BaseSourceFileContext : public SourceFileContext {
  public:
    BaseSourceFileContext(SourceFileContext *ctx);

    ModuleHeaderContext *moduleHeader();
    antlr4::tree::TerminalNode *EOF();
    ImportsSectionContext *importsSection();
    ImplsSectionContext *implsSection();
    FlagsSectionContext *flagsSection();
    SourcesContext *sources();

    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
  };

  SourceFileContext* sourceFile();

  class  ModuleHeaderContext : public antlr4::ParserRuleContext {
  public:
    ModuleHeaderContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *MODULE();
    ModuleIDContext *moduleID();
    antlr4::tree::TerminalNode *PUB();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  ModuleHeaderContext* moduleHeader();

  class  ImplementsHeaderContext : public antlr4::ParserRuleContext {
  public:
    ImplementsHeaderContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *IMPLEMENTS();
    ModuleIDContext *moduleID();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  ImplementsHeaderContext* implementsHeader();

  class  WorkspaceContext : public antlr4::ParserRuleContext {
  public:
    WorkspaceContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *WORKSPACE();
    antlr4::tree::TerminalNode *LBRACE();
    PackagesSectionContext *packagesSection();
    antlr4::tree::TerminalNode *RBRACE();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  WorkspaceContext* workspace();

  class  PackagesSectionContext : public antlr4::ParserRuleContext {
  public:
    PackagesSectionContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *PACKAGES();
    antlr4::tree::TerminalNode *LBRACE();
    antlr4::tree::TerminalNode *RBRACE();
    std::vector<PackageRuleContext *> packageRule();
    PackageRuleContext* packageRule(size_t i);


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  PackagesSectionContext* packagesSection();

  class  PackageRuleContext : public antlr4::ParserRuleContext {
  public:
    PackageRuleContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *PREFIX();
    ModuleIDContext *moduleID();
    antlr4::tree::TerminalNode *IN();
    FilenameContext *filename();
    antlr4::tree::TerminalNode *MODULE();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  PackageRuleContext* packageRule();

  class  ImportsSectionContext : public antlr4::ParserRuleContext {
  public:
    ImportsSectionContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *IMPORTS();
    antlr4::tree::TerminalNode *LBRACE();
    antlr4::tree::TerminalNode *RBRACE();
    std::vector<ModuleIDContext *> moduleID();
    ModuleIDContext* moduleID(size_t i);


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  ImportsSectionContext* importsSection();

  class  ImplsSectionContext : public antlr4::ParserRuleContext {
  public:
    ImplsSectionContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *IMPLS();
    antlr4::tree::TerminalNode *LBRACE();
    antlr4::tree::TerminalNode *RBRACE();
    std::vector<FilenameContext *> filename();
    FilenameContext* filename(size_t i);


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  ImplsSectionContext* implsSection();

  class  FlagsSectionContext : public antlr4::ParserRuleContext {
  public:
    FlagsSectionContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *FLAGS();
    antlr4::tree::TerminalNode *LBRACE();
    antlr4::tree::TerminalNode *RBRACE();
    std::vector<FilenameContext *> filename();
    FilenameContext* filename(size_t i);


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  FlagsSectionContext* flagsSection();

  class  ModuleIDContext : public antlr4::ParserRuleContext {
  public:
    ModuleIDContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    std::vector<antlr4::tree::TerminalNode *> IDENTIFIER();
    antlr4::tree::TerminalNode* IDENTIFIER(size_t i);
    std::vector<antlr4::tree::TerminalNode *> REGION();
    antlr4::tree::TerminalNode* REGION(size_t i);
    std::vector<antlr4::tree::TerminalNode *> SYNC();
    antlr4::tree::TerminalNode* SYNC(size_t i);
    std::vector<antlr4::tree::TerminalNode *> DOT();
    antlr4::tree::TerminalNode* DOT(size_t i);


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  ModuleIDContext* moduleID();

  class  FilenameContext : public antlr4::ParserRuleContext {
  public:
    FilenameContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *STRING_LITERAL();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  FilenameContext* filename();

  class  SourcesContext : public antlr4::ParserRuleContext {
  public:
    SourcesContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    std::vector<SourceContext *> source();
    SourceContext* source(size_t i);


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  SourcesContext* sources();

  class  SourceContext : public antlr4::ParserRuleContext {
  public:
    SourceContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    DeclNoExportContext *declNoExport();
    FunctionNoExportContext *functionNoExport();
    antlr4::tree::TerminalNode *PUB();
    TraitDeclContext *traitDecl();
    ImplBlockContext *implBlock();
    ScopeBlockContext *scopeBlock();
    ExternBlockContext *externBlock();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  SourceContext* source();

  class  ExternBlockContext : public antlr4::ParserRuleContext {
  public:
    ExternBlockContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *EXTERN();
    antlr4::tree::TerminalNode *LBRACE();
    antlr4::tree::TerminalNode *RBRACE();
    std::vector<ExternItemContext *> externItem();
    ExternItemContext* externItem(size_t i);


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  ExternBlockContext* externBlock();

  class  ExternItemContext : public antlr4::ParserRuleContext {
  public:
    ExternItemContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    DeclNoExportContext *declNoExport();
    antlr4::tree::TerminalNode *FN();
    IdContext *id();
    FunctionArgsContext *functionArgs();
    antlr4::tree::TerminalNode *ARROW();
    Type_Context *type_();
    antlr4::tree::TerminalNode *PUB();
    TypeAbstractionContext *typeAbstraction();
    TraitDeclContext *traitDecl();
    ExternImplBlockContext *externImplBlock();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  ExternItemContext* externItem();

  class  ExternImplBlockContext : public antlr4::ParserRuleContext {
  public:
    ExternImplBlockContext(antlr4::ParserRuleContext *parent, size_t invokingState);
   
    ExternImplBlockContext() = default;
    void copyFrom(ExternImplBlockContext *context);
    using antlr4::ParserRuleContext::copyFrom;

    virtual size_t getRuleIndex() const override;

   
  };

  class  ExternTraitImplContext : public ExternImplBlockContext {
  public:
    ExternTraitImplContext(ExternImplBlockContext *ctx);

    antlr4::tree::TerminalNode *IMPL();
    std::vector<Type_Context *> type_();
    Type_Context* type_(size_t i);
    antlr4::tree::TerminalNode *FOR();
    antlr4::tree::TerminalNode *LBRACE();
    antlr4::tree::TerminalNode *RBRACE();
    TypeAbstractionContext *typeAbstraction();
    std::vector<ExternMethodContext *> externMethod();
    ExternMethodContext* externMethod(size_t i);

    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
  };

  class  ExternInherentImplContext : public ExternImplBlockContext {
  public:
    ExternInherentImplContext(ExternImplBlockContext *ctx);

    antlr4::tree::TerminalNode *IMPL();
    Type_Context *type_();
    antlr4::tree::TerminalNode *LBRACE();
    antlr4::tree::TerminalNode *RBRACE();
    TypeAbstractionContext *typeAbstraction();
    std::vector<ExternMethodContext *> externMethod();
    ExternMethodContext* externMethod(size_t i);

    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
  };

  ExternImplBlockContext* externImplBlock();

  class  ExternMethodContext : public antlr4::ParserRuleContext {
  public:
    ExternMethodContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *FN();
    IdContext *id();
    FunctionArgsContext *functionArgs();
    antlr4::tree::TerminalNode *ARROW();
    Type_Context *type_();
    TypeAbstractionContext *typeAbstraction();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  ExternMethodContext* externMethod();

  class  ScopeBlockContext : public antlr4::ParserRuleContext {
  public:
    ScopeBlockContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *SCOPE();
    TypeAbstractionContext *typeAbstraction();
    antlr4::tree::TerminalNode *LBRACE();
    antlr4::tree::TerminalNode *RBRACE();
    FunctionArgsContext *functionArgs();
    std::vector<SourceContext *> source();
    SourceContext* source(size_t i);


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  ScopeBlockContext* scopeBlock();

  class  TraitDeclContext : public antlr4::ParserRuleContext {
  public:
    TraitDeclContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *TRAIT();
    IdContext *id();
    antlr4::tree::TerminalNode *LBRACE();
    antlr4::tree::TerminalNode *RBRACE();
    TypeAbstractionContext *typeAbstraction();
    std::vector<TraitMethodContext *> traitMethod();
    TraitMethodContext* traitMethod(size_t i);


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  TraitDeclContext* traitDecl();

  class  TraitMethodContext : public antlr4::ParserRuleContext {
  public:
    TraitMethodContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *FN();
    IdContext *id();
    FunctionArgsContext *functionArgs();
    antlr4::tree::TerminalNode *ARROW();
    Type_Context *type_();
    TypeAbstractionContext *typeAbstraction();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  TraitMethodContext* traitMethod();

  class  ImplBlockContext : public antlr4::ParserRuleContext {
  public:
    ImplBlockContext(antlr4::ParserRuleContext *parent, size_t invokingState);
   
    ImplBlockContext() = default;
    void copyFrom(ImplBlockContext *context);
    using antlr4::ParserRuleContext::copyFrom;

    virtual size_t getRuleIndex() const override;

   
  };

  class  InherentImplContext : public ImplBlockContext {
  public:
    InherentImplContext(ImplBlockContext *ctx);

    antlr4::tree::TerminalNode *IMPL();
    Type_Context *type_();
    antlr4::tree::TerminalNode *LBRACE();
    antlr4::tree::TerminalNode *RBRACE();
    TypeAbstractionContext *typeAbstraction();
    std::vector<FunctionNoExportContext *> functionNoExport();
    FunctionNoExportContext* functionNoExport(size_t i);

    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
  };

  class  TraitImplContext : public ImplBlockContext {
  public:
    TraitImplContext(ImplBlockContext *ctx);

    antlr4::tree::TerminalNode *IMPL();
    std::vector<Type_Context *> type_();
    Type_Context* type_(size_t i);
    antlr4::tree::TerminalNode *FOR();
    antlr4::tree::TerminalNode *LBRACE();
    antlr4::tree::TerminalNode *RBRACE();
    TypeAbstractionContext *typeAbstraction();
    std::vector<FunctionNoExportContext *> functionNoExport();
    FunctionNoExportContext* functionNoExport(size_t i);

    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
  };

  ImplBlockContext* implBlock();

  class  DeclNoExportContext : public antlr4::ParserRuleContext {
  public:
    DeclNoExportContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    DeclNoTermContext *declNoTerm();
    antlr4::tree::TerminalNode *DECL();
    TermDeclContext *termDecl();
    antlr4::tree::TerminalNode *PUB();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  DeclNoExportContext* declNoExport();

  class  FunctionNoExportContext : public antlr4::ParserRuleContext {
  public:
    FunctionNoExportContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *FN();
    IdContext *id();
    FunctionArgsContext *functionArgs();
    antlr4::tree::TerminalNode *ARROW();
    Type_Context *type_();
    BlockExprContext *blockExpr();
    TypeAbstractionContext *typeAbstraction();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  FunctionNoExportContext* functionNoExport();

  class  FunctionArgsContext : public antlr4::ParserRuleContext {
  public:
    FunctionArgsContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *LPAREN();
    antlr4::tree::TerminalNode *RPAREN();
    std::vector<ArgContext *> arg();
    ArgContext* arg(size_t i);
    std::vector<antlr4::tree::TerminalNode *> COMMA();
    antlr4::tree::TerminalNode* COMMA(size_t i);


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  FunctionArgsContext* functionArgs();

  class  ArgContext : public antlr4::ParserRuleContext {
  public:
    ArgContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *IDENTIFIER();
    antlr4::tree::TerminalNode *COLON();
    Type_Context *type_();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  ArgContext* arg();

  class  DeclContext : public antlr4::ParserRuleContext {
  public:
    DeclContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *PUB();
    UnexportedDeclContext *unexportedDecl();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  DeclContext* decl();

  class  UnexportedDeclContext : public antlr4::ParserRuleContext {
  public:
    UnexportedDeclContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    TermDeclContext *termDecl();
    TypeDeclContext *typeDecl();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  UnexportedDeclContext* unexportedDecl();

  class  DeclNoTermContext : public antlr4::ParserRuleContext {
  public:
    DeclNoTermContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *PUB();
    TypeDeclContext *typeDecl();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  DeclNoTermContext* declNoTerm();

  class  TermDeclContext : public antlr4::ParserRuleContext {
  public:
    TermDeclContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    IdContext *id();
    antlr4::tree::TerminalNode *COLON();
    Type_Context *type_();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  TermDeclContext* termDecl();

  class  TypeDeclContext : public antlr4::ParserRuleContext {
  public:
    TypeDeclContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *TYPE();
    IdContext *id();
    TypeAbstractionContext *typeAbstraction();
    antlr4::tree::TerminalNode *ASSIGN();
    Type_Context *type_();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  TypeDeclContext* typeDecl();

  class  TypeAbstractionContext : public antlr4::ParserRuleContext {
  public:
    TypeAbstractionContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *LBRACKET();
    std::vector<BoundedTvarContext *> boundedTvar();
    BoundedTvarContext* boundedTvar(size_t i);
    antlr4::tree::TerminalNode *RBRACKET();
    std::vector<antlr4::tree::TerminalNode *> COMMA();
    antlr4::tree::TerminalNode* COMMA(size_t i);


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  TypeAbstractionContext* typeAbstraction();

  class  BoundedTvarContext : public antlr4::ParserRuleContext {
  public:
    BoundedTvarContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    TvarContext *tvar();
    antlr4::tree::TerminalNode *COLON();
    TraitBoundContext *traitBound();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  BoundedTvarContext* boundedTvar();

  class  TvarContext : public antlr4::ParserRuleContext {
  public:
    TvarContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *SINGLE_QUOTE();
    antlr4::tree::TerminalNode *IDENTIFIER();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  TvarContext* tvar();

  class  TraitBoundContext : public antlr4::ParserRuleContext {
  public:
    TraitBoundContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    std::vector<Type_Context *> type_();
    Type_Context* type_(size_t i);
    std::vector<antlr4::tree::TerminalNode *> PLUS();
    antlr4::tree::TerminalNode* PLUS(size_t i);


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  TraitBoundContext* traitBound();

  class  Type_Context : public antlr4::ParserRuleContext {
  public:
    Type_Context(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    ForallTypeContext *forallType();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  Type_Context* type_();

  class  ForallTypeContext : public antlr4::ParserRuleContext {
  public:
    ForallTypeContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *FORALL();
    TypeAbstractionContext *typeAbstraction();
    FunctionTypeContext *functionType();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  ForallTypeContext* forallType();

  class  FunctionTypeContext : public antlr4::ParserRuleContext {
  public:
    FunctionTypeContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    PtrTypeContext *ptrType();
    antlr4::tree::TerminalNode *ARROW();
    FunctionTypeContext *functionType();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  FunctionTypeContext* functionType();

  class  PtrTypeContext : public antlr4::ParserRuleContext {
  public:
    PtrTypeContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *AMP();
    PtrTypeContext *ptrType();
    AppTypeContext *appType();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  PtrTypeContext* ptrType();

  class  AppTypeContext : public antlr4::ParserRuleContext {
  public:
    AppTypeContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    PrimaryTypeContext *primaryType();
    AppTypeContext *appType();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  AppTypeContext* appType();
  AppTypeContext* appType(int precedence);
  class  PrimaryTypeContext : public antlr4::ParserRuleContext {
  public:
    PrimaryTypeContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    ArrayTypeContext *arrayType();
    StructTypeContext *structType();
    TupleTypeContext *tupleType();
    VariantTypeContext *variantType();
    RegionPtrTypeContext *regionPtrType();
    antlr4::tree::TerminalNode *SINGLE_QUOTE();
    antlr4::tree::TerminalNode *IDENTIFIER();
    IdContext *id();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  PrimaryTypeContext* primaryType();

  class  RegionPtrTypeContext : public antlr4::ParserRuleContext {
  public:
    RegionPtrTypeContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *DOT();
    std::vector<antlr4::tree::TerminalNode *> IDENTIFIER();
    antlr4::tree::TerminalNode* IDENTIFIER(size_t i);
    antlr4::tree::TerminalNode *SINGLE_QUOTE();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  RegionPtrTypeContext* regionPtrType();

  class  ArrayTypeContext : public antlr4::ParserRuleContext {
  public:
    ArrayTypeContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *LBRACKET();
    Type_Context *type_();
    antlr4::tree::TerminalNode *RBRACKET();
    antlr4::tree::TerminalNode *COMMA();
    antlr4::tree::TerminalNode *INT_LITERAL();
    antlr4::tree::TerminalNode *MINUS();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  ArrayTypeContext* arrayType();

  class  StructTypeContext : public antlr4::ParserRuleContext {
  public:
    StructTypeContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *STRUCT();
    antlr4::tree::TerminalNode *LBRACE();
    antlr4::tree::TerminalNode *RBRACE();
    FieldsContext *fields();
    antlr4::tree::TerminalNode *COMMA();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  StructTypeContext* structType();

  class  FieldsContext : public antlr4::ParserRuleContext {
  public:
    FieldsContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    std::vector<FieldContext *> field();
    FieldContext* field(size_t i);
    std::vector<antlr4::tree::TerminalNode *> COMMA();
    antlr4::tree::TerminalNode* COMMA(size_t i);


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  FieldsContext* fields();

  class  FieldContext : public antlr4::ParserRuleContext {
  public:
    FieldContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    IdContext *id();
    antlr4::tree::TerminalNode *COLON();
    Type_Context *type_();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  FieldContext* field();

  class  TupleTypeContext : public antlr4::ParserRuleContext {
  public:
    TupleTypeContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *LPAREN();
    antlr4::tree::TerminalNode *RPAREN();
    std::vector<Type_Context *> type_();
    Type_Context* type_(size_t i);
    std::vector<antlr4::tree::TerminalNode *> COMMA();
    antlr4::tree::TerminalNode* COMMA(size_t i);


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  TupleTypeContext* tupleType();

  class  VariantTypeContext : public antlr4::ParserRuleContext {
  public:
    VariantTypeContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *VARIANT();
    antlr4::tree::TerminalNode *LBRACE();
    antlr4::tree::TerminalNode *RBRACE();
    TagsContext *tags();
    antlr4::tree::TerminalNode *COMMA();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  VariantTypeContext* variantType();

  class  TagsContext : public antlr4::ParserRuleContext {
  public:
    TagsContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    std::vector<TagContext *> tag();
    TagContext* tag(size_t i);
    std::vector<antlr4::tree::TerminalNode *> COMMA();
    antlr4::tree::TerminalNode* COMMA(size_t i);


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  TagsContext* tags();

  class  TagContext : public antlr4::ParserRuleContext {
  public:
    TagContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    IdContext *id();
    Type_Context *type_();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  TagContext* tag();

  class  ExpressionContext : public antlr4::ParserRuleContext {
  public:
    ExpressionContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    ExpressionWithoutBlockContext *expressionWithoutBlock();
    ExpressionWithBlockContext *expressionWithBlock();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  ExpressionContext* expression();

  class  ExpressionWithoutBlockContext : public antlr4::ParserRuleContext {
  public:
    ExpressionWithoutBlockContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    AssignTermContext *assignTerm();
    OperatorExprContext *operatorExpr();
    ReturnTermContext *returnTerm();
    BreakTermContext *breakTerm();
    ContinueTermContext *continueTerm();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  ExpressionWithoutBlockContext* expressionWithoutBlock();

  class  ExpressionWithBlockContext : public antlr4::ParserRuleContext {
  public:
    ExpressionWithBlockContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    BlockExprContext *blockExpr();
    IfTermContext *ifTerm();
    ForTermContext *forTerm();
    LambdaTermContext *lambdaTerm();
    MatchTermContext *matchTerm();
    RegionTermContext *regionTerm();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  ExpressionWithBlockContext* expressionWithBlock();

  class  AssignLhsContext : public antlr4::ParserRuleContext {
  public:
    AssignLhsContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    IdContext *id();
    std::vector<antlr4::tree::TerminalNode *> DOT();
    antlr4::tree::TerminalNode* DOT(size_t i);
    std::vector<antlr4::tree::TerminalNode *> IDENTIFIER();
    antlr4::tree::TerminalNode* IDENTIFIER(size_t i);
    std::vector<antlr4::tree::TerminalNode *> INT_LITERAL();
    antlr4::tree::TerminalNode* INT_LITERAL(size_t i);
    antlr4::tree::TerminalNode *MUL();
    PrimaryExprContext *primaryExpr();
    antlr4::tree::TerminalNode *LPAREN();
    antlr4::tree::TerminalNode *RPAREN();
    TupleExprContext *tupleExpr();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  AssignLhsContext* assignLhs();

  class  AssignTermContext : public antlr4::ParserRuleContext {
  public:
    AssignTermContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    AssignLhsContext *assignLhs();
    antlr4::tree::TerminalNode *LARROW();
    ExpressionContext *expression();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  AssignTermContext* assignTerm();

  class  ReturnTermContext : public antlr4::ParserRuleContext {
  public:
    ReturnTermContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *RETURN();
    ExpressionWithoutBlockContext *expressionWithoutBlock();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  ReturnTermContext* returnTerm();

  class  BreakTermContext : public antlr4::ParserRuleContext {
  public:
    BreakTermContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *BREAK();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  BreakTermContext* breakTerm();

  class  ContinueTermContext : public antlr4::ParserRuleContext {
  public:
    ContinueTermContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *CONTINUE();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  ContinueTermContext* continueTerm();

  class  IfTermContext : public antlr4::ParserRuleContext {
  public:
    IfTermContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *IF();
    ExpressionWithoutBlockContext *expressionWithoutBlock();
    std::vector<BlockExprContext *> blockExpr();
    BlockExprContext* blockExpr(size_t i);
    antlr4::tree::TerminalNode *ELSE();
    IfTermContext *ifTerm();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  IfTermContext* ifTerm();

  class  ForTermContext : public antlr4::ParserRuleContext {
  public:
    ForTermContext(antlr4::ParserRuleContext *parent, size_t invokingState);
   
    ForTermContext() = default;
    void copyFrom(ForTermContext *context);
    using antlr4::ParserRuleContext::copyFrom;

    virtual size_t getRuleIndex() const override;

   
  };

  class  ForCondTermContext : public ForTermContext {
  public:
    ForCondTermContext(ForTermContext *ctx);

    antlr4::tree::TerminalNode *FOR();
    BlockExprContext *blockExpr();
    ExpressionWithoutBlockContext *expressionWithoutBlock();

    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
  };

  class  ForInTermContext : public ForTermContext {
  public:
    ForInTermContext(ForTermContext *ctx);

    antlr4::tree::TerminalNode *FOR();
    PatternContext *pattern();
    antlr4::tree::TerminalNode *IN();
    ExpressionWithoutBlockContext *expressionWithoutBlock();
    BlockExprContext *blockExpr();

    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
  };

  ForTermContext* forTerm();

  class  CaptureListContext : public antlr4::ParserRuleContext {
  public:
    CaptureListContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *LBRACKET();
    std::vector<CaptureItemContext *> captureItem();
    CaptureItemContext* captureItem(size_t i);
    antlr4::tree::TerminalNode *RBRACKET();
    std::vector<antlr4::tree::TerminalNode *> COMMA();
    antlr4::tree::TerminalNode* COMMA(size_t i);


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  CaptureListContext* captureList();

  class  CaptureItemContext : public antlr4::ParserRuleContext {
  public:
    CaptureItemContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *IDENTIFIER();
    antlr4::tree::TerminalNode *AMP();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  CaptureItemContext* captureItem();

  class  LambdaArgContext : public antlr4::ParserRuleContext {
  public:
    LambdaArgContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *IDENTIFIER();
    antlr4::tree::TerminalNode *COLON();
    Type_Context *type_();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  LambdaArgContext* lambdaArg();

  class  LambdaArgsContext : public antlr4::ParserRuleContext {
  public:
    LambdaArgsContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *LPAREN();
    antlr4::tree::TerminalNode *RPAREN();
    std::vector<LambdaArgContext *> lambdaArg();
    LambdaArgContext* lambdaArg(size_t i);
    std::vector<antlr4::tree::TerminalNode *> COMMA();
    antlr4::tree::TerminalNode* COMMA(size_t i);


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  LambdaArgsContext* lambdaArgs();

  class  LambdaTermContext : public antlr4::ParserRuleContext {
  public:
    LambdaTermContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *FN();
    LambdaArgsContext *lambdaArgs();
    BlockExprContext *blockExpr();
    TypeAbstractionContext *typeAbstraction();
    CaptureListContext *captureList();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  LambdaTermContext* lambdaTerm();

  class  MatchTermContext : public antlr4::ParserRuleContext {
  public:
    MatchTermContext(antlr4::ParserRuleContext *parent, size_t invokingState);
   
    MatchTermContext() = default;
    void copyFrom(MatchTermContext *context);
    using antlr4::ParserRuleContext::copyFrom;

    virtual size_t getRuleIndex() const override;

   
  };

  class  MatchCondTermContext : public MatchTermContext {
  public:
    MatchCondTermContext(MatchTermContext *ctx);

    antlr4::tree::TerminalNode *MATCH();
    antlr4::tree::TerminalNode *LBRACE();
    CondMatchArmsContext *condMatchArms();
    antlr4::tree::TerminalNode *RBRACE();
    antlr4::tree::TerminalNode *COMMA();

    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
  };

  class  MatchExprTermContext : public MatchTermContext {
  public:
    MatchExprTermContext(MatchTermContext *ctx);

    antlr4::tree::TerminalNode *MATCH();
    ExpressionContext *expression();
    antlr4::tree::TerminalNode *LBRACE();
    MatchArmsContext *matchArms();
    antlr4::tree::TerminalNode *RBRACE();
    antlr4::tree::TerminalNode *COMMA();

    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
  };

  MatchTermContext* matchTerm();

  class  MatchArmsContext : public antlr4::ParserRuleContext {
  public:
    MatchArmsContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    std::vector<MatchArmContext *> matchArm();
    MatchArmContext* matchArm(size_t i);
    std::vector<antlr4::tree::TerminalNode *> COMMA();
    antlr4::tree::TerminalNode* COMMA(size_t i);


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  MatchArmsContext* matchArms();

  class  MatchArmContext : public antlr4::ParserRuleContext {
  public:
    MatchArmContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    IdContext *id();
    antlr4::tree::TerminalNode *FAT_ARROW();
    ExpressionContext *expression();
    PatternContext *pattern();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  MatchArmContext* matchArm();

  class  CondMatchArmsContext : public antlr4::ParserRuleContext {
  public:
    CondMatchArmsContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    std::vector<CondMatchArmContext *> condMatchArm();
    CondMatchArmContext* condMatchArm(size_t i);
    std::vector<antlr4::tree::TerminalNode *> COMMA();
    antlr4::tree::TerminalNode* COMMA(size_t i);


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  CondMatchArmsContext* condMatchArms();

  class  CondMatchArmContext : public antlr4::ParserRuleContext {
  public:
    CondMatchArmContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    std::vector<ExpressionContext *> expression();
    ExpressionContext* expression(size_t i);
    antlr4::tree::TerminalNode *FAT_ARROW();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  CondMatchArmContext* condMatchArm();

  class  PatternContext : public antlr4::ParserRuleContext {
  public:
    PatternContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *IDENTIFIER();
    antlr4::tree::TerminalNode *AMP();
    antlr4::tree::TerminalNode *LPAREN();
    std::vector<PatternContext *> pattern();
    PatternContext* pattern(size_t i);
    antlr4::tree::TerminalNode *RPAREN();
    std::vector<antlr4::tree::TerminalNode *> COMMA();
    antlr4::tree::TerminalNode* COMMA(size_t i);
    antlr4::tree::TerminalNode *LBRACE();
    std::vector<StructPatFieldContext *> structPatField();
    StructPatFieldContext* structPatField(size_t i);
    antlr4::tree::TerminalNode *RBRACE();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  PatternContext* pattern();

  class  StructPatFieldContext : public antlr4::ParserRuleContext {
  public:
    StructPatFieldContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *IDENTIFIER();
    antlr4::tree::TerminalNode *COLON();
    PatternContext *pattern();
    antlr4::tree::TerminalNode *AMP();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  StructPatFieldContext* structPatField();

  class  RegionTermContext : public antlr4::ParserRuleContext {
  public:
    RegionTermContext(antlr4::ParserRuleContext *parent, size_t invokingState);
   
    RegionTermContext() = default;
    void copyFrom(RegionTermContext *context);
    using antlr4::ParserRuleContext::copyFrom;

    virtual size_t getRuleIndex() const override;

   
  };

  class  SyncRegionTermContext : public RegionTermContext {
  public:
    SyncRegionTermContext(RegionTermContext *ctx);

    antlr4::tree::TerminalNode *SYNC();
    antlr4::tree::TerminalNode *REGION();
    std::vector<antlr4::tree::TerminalNode *> IDENTIFIER();
    antlr4::tree::TerminalNode* IDENTIFIER(size_t i);
    antlr4::tree::TerminalNode *COLON();
    BlockExprContext *blockExpr();
    CaptureListContext *captureList();

    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
  };

  class  LexicalRegionTermContext : public RegionTermContext {
  public:
    LexicalRegionTermContext(RegionTermContext *ctx);

    antlr4::tree::TerminalNode *REGION();
    std::vector<antlr4::tree::TerminalNode *> IDENTIFIER();
    antlr4::tree::TerminalNode* IDENTIFIER(size_t i);
    antlr4::tree::TerminalNode *COLON();
    BlockExprContext *blockExpr();

    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
  };

  RegionTermContext* regionTerm();

  class  BlockExprContext : public antlr4::ParserRuleContext {
  public:
    BlockExprContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *LBRACE();
    BlockStatementsContext *blockStatements();
    antlr4::tree::TerminalNode *RBRACE();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  BlockExprContext* blockExpr();

  class  BlockStatementsContext : public antlr4::ParserRuleContext {
  public:
    BlockStatementsContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    StatementsContext *statements();
    ExpressionWithoutBlockContext *expressionWithoutBlock();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  BlockStatementsContext* blockStatements();

  class  StatementsContext : public antlr4::ParserRuleContext {
  public:
    StatementsContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    std::vector<StatementContext *> statement();
    StatementContext* statement(size_t i);


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  StatementsContext* statements();

  class  StatementContext : public antlr4::ParserRuleContext {
  public:
    StatementContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    LetStatementContext *letStatement();
    ExpressionStatementContext *expressionStatement();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  StatementContext* statement();

  class  LetStatementContext : public antlr4::ParserRuleContext {
  public:
    LetStatementContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *LET();
    PatternContext *pattern();
    antlr4::tree::TerminalNode *ASSIGN();
    ExpressionContext *expression();
    antlr4::tree::TerminalNode *SEMI();
    antlr4::tree::TerminalNode *COLON();
    Type_Context *type_();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  LetStatementContext* letStatement();

  class  ExpressionStatementContext : public antlr4::ParserRuleContext {
  public:
    ExpressionStatementContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    ExpressionWithoutBlockContext *expressionWithoutBlock();
    antlr4::tree::TerminalNode *SEMI();
    ExpressionWithBlockContext *expressionWithBlock();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  ExpressionStatementContext* expressionStatement();

  class  OperatorExprContext : public antlr4::ParserRuleContext {
  public:
    OperatorExprContext(antlr4::ParserRuleContext *parent, size_t invokingState);
   
    OperatorExprContext() = default;
    void copyFrom(OperatorExprContext *context);
    using antlr4::ParserRuleContext::copyFrom;

    virtual size_t getRuleIndex() const override;

   
  };

  class  OpBinaryContext : public OperatorExprContext {
  public:
    OpBinaryContext(OperatorExprContext *ctx);

    antlr4::Token *op = nullptr;
    std::vector<OperatorExprContext *> operatorExpr();
    OperatorExprContext* operatorExpr(size_t i);
    antlr4::tree::TerminalNode *MUL();
    antlr4::tree::TerminalNode *DIV();
    antlr4::tree::TerminalNode *MOD();
    TypeApplicativeArgsContext *typeApplicativeArgs();
    antlr4::tree::TerminalNode *PLUS();
    antlr4::tree::TerminalNode *MINUS();
    antlr4::tree::TerminalNode *GT();
    antlr4::tree::TerminalNode *GE();
    antlr4::tree::TerminalNode *LT();
    antlr4::tree::TerminalNode *LE();
    antlr4::tree::TerminalNode *NE();
    antlr4::tree::TerminalNode *EQ();
    antlr4::tree::TerminalNode *AND();
    antlr4::tree::TerminalNode *OR();

    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
  };

  class  OpApplicativeContext : public OperatorExprContext {
  public:
    OpApplicativeContext(OperatorExprContext *ctx);

    ApplicativeExprContext *applicativeExpr();

    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
  };

  class  OpUnaryContext : public OperatorExprContext {
  public:
    OpUnaryContext(OperatorExprContext *ctx);

    antlr4::Token *op = nullptr;
    OperatorExprContext *operatorExpr();
    antlr4::tree::TerminalNode *NOT();
    antlr4::tree::TerminalNode *MINUS();
    TypeApplicativeArgsContext *typeApplicativeArgs();

    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
  };

  class  OpIsContext : public OperatorExprContext {
  public:
    OpIsContext(OperatorExprContext *ctx);

    OperatorExprContext *operatorExpr();
    antlr4::tree::TerminalNode *IS();
    IdContext *id();
    PatternContext *pattern();

    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
  };

  OperatorExprContext* operatorExpr();
  OperatorExprContext* operatorExpr(int precedence);
  class  ApplicativeExprContext : public antlr4::ParserRuleContext {
  public:
    ApplicativeExprContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    TypeApplicativeExprContext *typeApplicativeExpr();
    ApplicativeExprContext *applicativeExpr();
    BasePrimaryExprContext *basePrimaryExpr();
    antlr4::tree::TerminalNode *QUESTION();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  ApplicativeExprContext* applicativeExpr();
  ApplicativeExprContext* applicativeExpr(int precedence);
  class  TypeApplicativeExprContext : public antlr4::ParserRuleContext {
  public:
    TypeApplicativeExprContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    PrimaryExprContext *primaryExpr();
    TypeApplicativeArgsContext *typeApplicativeArgs();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  TypeApplicativeExprContext* typeApplicativeExpr();

  class  TypeApplicativeArgsContext : public antlr4::ParserRuleContext {
  public:
    TypeApplicativeArgsContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *LBRACKET();
    std::vector<Type_Context *> type_();
    Type_Context* type_(size_t i);
    antlr4::tree::TerminalNode *RBRACKET();
    std::vector<antlr4::tree::TerminalNode *> COMMA();
    antlr4::tree::TerminalNode* COMMA(size_t i);


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  TypeApplicativeArgsContext* typeApplicativeArgs();

  class  BasePrimaryExprContext : public antlr4::ParserRuleContext {
  public:
    BasePrimaryExprContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *AMP();
    ProjectionExprContext *projectionExpr();
    antlr4::tree::TerminalNode *INT_LITERAL();
    antlr4::tree::TerminalNode *FLOAT_LITERAL();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  BasePrimaryExprContext* basePrimaryExpr();

  class  PrimaryExprContext : public antlr4::ParserRuleContext {
  public:
    PrimaryExprContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *MUL();
    PrimaryExprContext *primaryExpr();
    BasePrimaryExprContext *basePrimaryExpr();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  PrimaryExprContext* primaryExpr();

  class  ProjectionExprContext : public antlr4::ParserRuleContext {
  public:
    ProjectionExprContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    DerefExprContext *derefExpr();
    ProjectionExprContext *projectionExpr();
    antlr4::tree::TerminalNode *DOT();
    antlr4::tree::TerminalNode *INT_LITERAL();
    antlr4::tree::TerminalNode *IDENTIFIER();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  ProjectionExprContext* projectionExpr();
  ProjectionExprContext* projectionExpr(int precedence);
  class  DerefExprContext : public antlr4::ParserRuleContext {
  public:
    DerefExprContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    InjectionExprContext *injectionExpr();
    antlr4::tree::TerminalNode *RUNE_LITERAL();
    antlr4::tree::TerminalNode *STRING_LITERAL();
    StructExprContext *structExpr();
    ParenExprContext *parenExpr();
    VarExprContext *varExpr();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  DerefExprContext* derefExpr();

  class  ParenExprContext : public antlr4::ParserRuleContext {
  public:
    ParenExprContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *LPAREN();
    antlr4::tree::TerminalNode *RPAREN();
    std::vector<ExpressionContext *> expression();
    ExpressionContext* expression(size_t i);
    std::vector<antlr4::tree::TerminalNode *> COMMA();
    antlr4::tree::TerminalNode* COMMA(size_t i);


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  ParenExprContext* parenExpr();

  class  InjectionExprContext : public antlr4::ParserRuleContext {
  public:
    InjectionExprContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *VARIANT();
    antlr4::tree::TerminalNode *LBRACE();
    Type_Context *type_();
    LabelValueContext *labelValue();
    antlr4::tree::TerminalNode *RBRACE();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  InjectionExprContext* injectionExpr();

  class  StructExprContext : public antlr4::ParserRuleContext {
  public:
    StructExprContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *STRUCT();
    antlr4::tree::TerminalNode *LBRACE();
    antlr4::tree::TerminalNode *RBRACE();
    Type_Context *type_();
    LabelValuesContext *labelValues();
    antlr4::tree::TerminalNode *COMMA();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  StructExprContext* structExpr();

  class  LabelValuesContext : public antlr4::ParserRuleContext {
  public:
    LabelValuesContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    std::vector<LabelValueContext *> labelValue();
    LabelValueContext* labelValue(size_t i);
    std::vector<antlr4::tree::TerminalNode *> COMMA();
    antlr4::tree::TerminalNode* COMMA(size_t i);


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  LabelValuesContext* labelValues();

  class  LabelValueContext : public antlr4::ParserRuleContext {
  public:
    LabelValueContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    IdContext *id();
    antlr4::tree::TerminalNode *ASSIGN();
    ExpressionContext *expression();
    antlr4::tree::TerminalNode *INT_LITERAL();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  LabelValueContext* labelValue();

  class  TupleExprContext : public antlr4::ParserRuleContext {
  public:
    TupleExprContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    antlr4::tree::TerminalNode *LPAREN();
    antlr4::tree::TerminalNode *RPAREN();
    TupleExprArgsContext *tupleExprArgs();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  TupleExprContext* tupleExpr();

  class  TupleExprArgsContext : public antlr4::ParserRuleContext {
  public:
    TupleExprArgsContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    std::vector<ExpressionContext *> expression();
    ExpressionContext* expression(size_t i);
    std::vector<antlr4::tree::TerminalNode *> COMMA();
    antlr4::tree::TerminalNode* COMMA(size_t i);


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  TupleExprArgsContext* tupleExprArgs();

  class  VarExprContext : public antlr4::ParserRuleContext {
  public:
    VarExprContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    IdContext *id();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  VarExprContext* varExpr();

  class  IdContext : public antlr4::ParserRuleContext {
  public:
    IdContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    IdTokensContext *idTokens();
    antlr4::tree::TerminalNode *LPAREN();
    antlr4::tree::TerminalNode *RPAREN();
    antlr4::tree::TerminalNode *OR();
    antlr4::tree::TerminalNode *AND();
    antlr4::tree::TerminalNode *NE();
    antlr4::tree::TerminalNode *EQ();
    antlr4::tree::TerminalNode *GT();
    antlr4::tree::TerminalNode *GE();
    antlr4::tree::TerminalNode *LT();
    antlr4::tree::TerminalNode *LE();
    antlr4::tree::TerminalNode *PLUS();
    antlr4::tree::TerminalNode *MINUS();
    antlr4::tree::TerminalNode *MUL();
    antlr4::tree::TerminalNode *DIV();
    antlr4::tree::TerminalNode *MOD();
    antlr4::tree::TerminalNode *NOT();


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  IdContext* id();

  class  IdTokensContext : public antlr4::ParserRuleContext {
  public:
    IdTokensContext(antlr4::ParserRuleContext *parent, size_t invokingState);
    virtual size_t getRuleIndex() const override;
    std::vector<antlr4::tree::TerminalNode *> IDENTIFIER();
    antlr4::tree::TerminalNode* IDENTIFIER(size_t i);
    std::vector<antlr4::tree::TerminalNode *> DOUBLE_COLON();
    antlr4::tree::TerminalNode* DOUBLE_COLON(size_t i);


    virtual antlrcpp::Any accept(antlr4::tree::ParseTreeVisitor *visitor) override;
   
  };

  IdTokensContext* idTokens();


  virtual bool sempred(antlr4::RuleContext *_localctx, size_t ruleIndex, size_t predicateIndex) override;
  bool appTypeSempred(AppTypeContext *_localctx, size_t predicateIndex);
  bool operatorExprSempred(OperatorExprContext *_localctx, size_t predicateIndex);
  bool applicativeExprSempred(ApplicativeExprContext *_localctx, size_t predicateIndex);
  bool projectionExprSempred(ProjectionExprContext *_localctx, size_t predicateIndex);

private:
  static std::vector<antlr4::dfa::DFA> _decisionToDFA;
  static antlr4::atn::PredictionContextCache _sharedContextCache;
  static std::vector<std::string> _ruleNames;
  static std::vector<std::string> _tokenNames;

  static std::vector<std::string> _literalNames;
  static std::vector<std::string> _symbolicNames;
  static antlr4::dfa::Vocabulary _vocabulary;
  static antlr4::atn::ATN _atn;
  static std::vector<uint16_t> _serializedATN;


  struct Initializer {
    Initializer();
  };
  static Initializer _init;
};

