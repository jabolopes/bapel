
// Generated from cpp_parser/bapel.g4 by ANTLR 4.9.2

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
    PLUS = 44, MINUS = 45, MUL = 46, DIV = 47, NOT = 48, AMP = 49, DOT = 50, 
    ASSIGN = 51, COMMA = 52, SEMI = 53, COLON = 54, LBRACE = 55, RBRACE = 56, 
    LPAREN = 57, RPAREN = 58, LBRACKET = 59, RBRACKET = 60, SINGLE_QUOTE = 61, 
    QUESTION = 62, IDENTIFIER = 63, INT_LITERAL = 64, FLOAT_LITERAL = 65, 
    RUNE_LITERAL = 66, STRING_LITERAL = 67, RAW_STRING_LITERAL = 68, UNTERMINATED_RUNE_LITERAL = 69, 
    UNTERMINATED_STRING_LITERAL = 70, UNTERMINATED_RAW_STRING_LITERAL = 71, 
    UNTERMINATED_BLOCK_COMMENT = 72, WS = 73, LINE_COMMENT = 74, BLOCK_COMMENT = 75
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

