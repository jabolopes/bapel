
// Generated from cpp_parser/bapel.g4 by ANTLR 4.9.2

#pragma once


#include "antlr4-runtime.h"




class  bapelLexer : public antlr4::Lexer {
public:
  enum {
    WORKSPACE = 1, PACKAGES = 2, PREFIX = 3, MODULE = 4, IMPLEMENTS = 5, 
    IMPORTS = 6, IMPLS = 7, FLAGS = 8, IN = 9, PUB = 10, DECL = 11, FN = 12, 
    TYPE = 13, FORALL = 14, STRUCT = 15, VARIANT = 16, MATCH = 17, LET = 18, 
    RETURN = 19, IF = 20, ELSE = 21, FOR = 22, BREAK = 23, CONTINUE = 24, 
    TRAIT = 25, IMPL = 26, DOUBLE_COLON = 27, ARROW = 28, FAT_ARROW = 29, 
    LARROW = 30, OR = 31, AND = 32, NE = 33, EQ = 34, GE = 35, LE = 36, 
    GT = 37, LT = 38, PLUS = 39, MINUS = 40, MUL = 41, DIV = 42, NOT = 43, 
    AMP = 44, DOT = 45, ASSIGN = 46, COMMA = 47, SEMI = 48, COLON = 49, 
    LBRACE = 50, RBRACE = 51, LPAREN = 52, RPAREN = 53, LBRACKET = 54, RBRACKET = 55, 
    SINGLE_QUOTE = 56, QUESTION = 57, IDENTIFIER = 58, INT_LITERAL = 59, 
    FLOAT_LITERAL = 60, RUNE_LITERAL = 61, STRING_LITERAL = 62, RAW_STRING_LITERAL = 63, 
    UNTERMINATED_RUNE_LITERAL = 64, UNTERMINATED_STRING_LITERAL = 65, UNTERMINATED_RAW_STRING_LITERAL = 66, 
    UNTERMINATED_BLOCK_COMMENT = 67, WS = 68, LINE_COMMENT = 69, BLOCK_COMMENT = 70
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

