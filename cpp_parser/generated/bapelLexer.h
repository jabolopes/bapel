
// Generated from cpp_parser/bapel.g4 by ANTLR 4.9.2

#pragma once


#include "antlr4-runtime.h"




class  bapelLexer : public antlr4::Lexer {
public:
  enum {
    WORKSPACE = 1, PACKAGES = 2, PREFIX = 3, MODULE = 4, IMPLEMENTS = 5, 
    IMPORTS = 6, IMPLS = 7, FLAGS = 8, IN = 9, PUB = 10, DECL = 11, FN = 12, 
    TYPE = 13, FORALL = 14, STRUCT = 15, VARIANT = 16, MATCH = 17, IS = 18, 
    REGION = 19, SCOPE = 20, LET = 21, RETURN = 22, IF = 23, ELSE = 24, 
    FOR = 25, BREAK = 26, CONTINUE = 27, TRAIT = 28, IMPL = 29, EXTERN = 30, 
    DOUBLE_COLON = 31, ARROW = 32, FAT_ARROW = 33, LARROW = 34, OR = 35, 
    AND = 36, NE = 37, EQ = 38, GE = 39, LE = 40, GT = 41, LT = 42, PLUS = 43, 
    MINUS = 44, MUL = 45, DIV = 46, NOT = 47, AMP = 48, DOT = 49, ASSIGN = 50, 
    COMMA = 51, SEMI = 52, COLON = 53, LBRACE = 54, RBRACE = 55, LPAREN = 56, 
    RPAREN = 57, LBRACKET = 58, RBRACKET = 59, SINGLE_QUOTE = 60, QUESTION = 61, 
    IDENTIFIER = 62, INT_LITERAL = 63, FLOAT_LITERAL = 64, RUNE_LITERAL = 65, 
    STRING_LITERAL = 66, RAW_STRING_LITERAL = 67, UNTERMINATED_RUNE_LITERAL = 68, 
    UNTERMINATED_STRING_LITERAL = 69, UNTERMINATED_RAW_STRING_LITERAL = 70, 
    UNTERMINATED_BLOCK_COMMENT = 71, WS = 72, LINE_COMMENT = 73, BLOCK_COMMENT = 74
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

