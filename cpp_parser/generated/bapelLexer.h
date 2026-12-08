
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
    CONTINUE = 26, TRAIT = 27, IMPL = 28, DOUBLE_COLON = 29, ARROW = 30, 
    FAT_ARROW = 31, LARROW = 32, OR = 33, AND = 34, NE = 35, EQ = 36, GE = 37, 
    LE = 38, GT = 39, LT = 40, PLUS = 41, MINUS = 42, MUL = 43, DIV = 44, 
    NOT = 45, AMP = 46, DOT = 47, ASSIGN = 48, COMMA = 49, SEMI = 50, COLON = 51, 
    LBRACE = 52, RBRACE = 53, LPAREN = 54, RPAREN = 55, LBRACKET = 56, RBRACKET = 57, 
    SINGLE_QUOTE = 58, QUESTION = 59, IDENTIFIER = 60, INT_LITERAL = 61, 
    FLOAT_LITERAL = 62, RUNE_LITERAL = 63, STRING_LITERAL = 64, RAW_STRING_LITERAL = 65, 
    UNTERMINATED_RUNE_LITERAL = 66, UNTERMINATED_STRING_LITERAL = 67, UNTERMINATED_RAW_STRING_LITERAL = 68, 
    UNTERMINATED_BLOCK_COMMENT = 69, WS = 70, LINE_COMMENT = 71, BLOCK_COMMENT = 72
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

