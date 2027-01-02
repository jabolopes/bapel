
// Generated from bapel.g4 by ANTLR 4.9.2

#pragma once


#include "antlr4-runtime.h"




class  bapelLexer : public antlr4::Lexer {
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

