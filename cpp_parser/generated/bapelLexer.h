
// Generated from cpp_parser/bapel.g4 by ANTLR 4.9.2

#pragma once


#include "antlr4-runtime.h"




class  bapelLexer : public antlr4::Lexer {
public:
  enum {
    WORKSPACE = 1, PACKAGES = 2, PREFIX = 3, MODULE = 4, IMPLEMENTS = 5, 
    IMPORTS = 6, IMPLS = 7, FLAGS = 8, IN = 9, PUB = 10, DECL = 11, FN = 12, 
    TYPE = 13, FORALL = 14, STRUCT = 15, VARIANT = 16, MATCH = 17, REGION = 18, 
    SCOPE = 19, LET = 20, RETURN = 21, IF = 22, ELSE = 23, FOR = 24, BREAK = 25, 
    CONTINUE = 26, TRAIT = 27, IMPL = 28, EXTERN = 29, DOUBLE_COLON = 30, 
    ARROW = 31, FAT_ARROW = 32, LARROW = 33, OR = 34, AND = 35, NE = 36, 
    EQ = 37, GE = 38, LE = 39, GT = 40, LT = 41, PLUS = 42, MINUS = 43, 
    MUL = 44, DIV = 45, NOT = 46, AMP = 47, DOT = 48, ASSIGN = 49, COMMA = 50, 
    SEMI = 51, COLON = 52, LBRACE = 53, RBRACE = 54, LPAREN = 55, RPAREN = 56, 
    LBRACKET = 57, RBRACKET = 58, SINGLE_QUOTE = 59, QUESTION = 60, IDENTIFIER = 61, 
    INT_LITERAL = 62, FLOAT_LITERAL = 63, RUNE_LITERAL = 64, STRING_LITERAL = 65, 
    RAW_STRING_LITERAL = 66, UNTERMINATED_RUNE_LITERAL = 67, UNTERMINATED_STRING_LITERAL = 68, 
    UNTERMINATED_RAW_STRING_LITERAL = 69, UNTERMINATED_BLOCK_COMMENT = 70, 
    WS = 71, LINE_COMMENT = 72, BLOCK_COMMENT = 73
  };

  explicit bapelLexer(antlr4::CharStream *input);
  ~bapelLexer();

  virtual std::string getGrammarFileName() const override;
  virtual const std::vector<std::string>& getRuleNames() const override;

  virtual const std::vector<std::string>& getChannelNames() const override;
  virtual const std::vector<std::string>& getModeNames() const override;
  virtual const std::vector<std::string>& getTokenNames() const override; // deprecated, use vocabulary instead
  virtual antlr4::dfa::Vocabulary& getVocabulary() const override;

  virtual const std::vector<uint16_t> getSerializedATN() const override;
  virtual const antlr4::atn::ATN& getATN() const override;

private:
  static std::vector<antlr4::dfa::DFA> _decisionToDFA;
  static antlr4::atn::PredictionContextCache _sharedContextCache;
  static std::vector<std::string> _ruleNames;
  static std::vector<std::string> _tokenNames;
  static std::vector<std::string> _channelNames;
  static std::vector<std::string> _modeNames;

  static std::vector<std::string> _literalNames;
  static std::vector<std::string> _symbolicNames;
  static antlr4::dfa::Vocabulary _vocabulary;
  static antlr4::atn::ATN _atn;
  static std::vector<uint16_t> _serializedATN;


  // Individual action functions triggered by action() above.

  // Individual semantic predicate functions triggered by sempred() above.

  struct Initializer {
    Initializer();
  };
  static Initializer _init;
};

