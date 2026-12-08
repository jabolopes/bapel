
// Generated from cpp_parser/bapel.g4 by ANTLR 4.9.2

#pragma once


#include "antlr4-runtime.h"




class  bapelLexer : public antlr4::Lexer {
public:
  enum {
    WORKSPACE = 1, PACKAGES = 2, PREFIX = 3, MODULE = 4, IMPLEMENTS = 5, 
    IMPORTS = 6, IMPLS = 7, FLAGS = 8, IN = 9, PUB = 10, DECL = 11, FN = 12, 
    TYPE = 13, FORALL = 14, STRUCT = 15, VARIANT = 16, MATCH = 17, REGION = 18, 
    LET = 19, RETURN = 20, IF = 21, ELSE = 22, FOR = 23, BREAK = 24, CONTINUE = 25, 
    TRAIT = 26, IMPL = 27, DOUBLE_COLON = 28, ARROW = 29, FAT_ARROW = 30, 
    LARROW = 31, OR = 32, AND = 33, NE = 34, EQ = 35, GE = 36, LE = 37, 
    GT = 38, LT = 39, PLUS = 40, MINUS = 41, MUL = 42, DIV = 43, NOT = 44, 
    AMP = 45, DOT = 46, ASSIGN = 47, COMMA = 48, SEMI = 49, COLON = 50, 
    LBRACE = 51, RBRACE = 52, LPAREN = 53, RPAREN = 54, LBRACKET = 55, RBRACKET = 56, 
    SINGLE_QUOTE = 57, QUESTION = 58, IDENTIFIER = 59, INT_LITERAL = 60, 
    FLOAT_LITERAL = 61, RUNE_LITERAL = 62, STRING_LITERAL = 63, RAW_STRING_LITERAL = 64, 
    UNTERMINATED_RUNE_LITERAL = 65, UNTERMINATED_STRING_LITERAL = 66, UNTERMINATED_RAW_STRING_LITERAL = 67, 
    UNTERMINATED_BLOCK_COMMENT = 68, WS = 69, LINE_COMMENT = 70, BLOCK_COMMENT = 71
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

