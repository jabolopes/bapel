grammar bapel;

// Entry points
sourceFile: moduleHeader importsSection? implsSection? flagsSection? sources? EOF # baseSourceFile
          | implementsHeader importsSection? implsSection? flagsSection? sources? EOF # implSourceFile
          ;

moduleHeader: PUB? MODULE moduleID;
implementsHeader: IMPLEMENTS moduleID;

workspace: WORKSPACE LBRACE packagesSection RBRACE;
packagesSection: PACKAGES LBRACE packageRule+ RBRACE;
packageRule: PREFIX moduleID IN filename
           | MODULE moduleID IN filename
           ;

// Shared sections
importsSection: IMPORTS LBRACE moduleID+ RBRACE;
implsSection: IMPLS LBRACE filename+ RBRACE;
flagsSection: FLAGS LBRACE filename+ RBRACE;

moduleID: (IDENTIFIER | REGION | SYNC) (DOT (IDENTIFIER | REGION | SYNC))*;
filename: STRING_LITERAL;

// Source
sources: source+;
source: declNoExport
      | functionNoExport
      | PUB functionNoExport
      | traitDecl
      | PUB traitDecl
      | implBlock
      | scopeBlock
      | externBlock
      ;

externBlock: EXTERN LBRACE externItem* RBRACE;
externItem: declNoExport
          | PUB? FN id typeAbstraction? functionArgs ARROW type_
          | traitDecl
          | PUB traitDecl
          | externImplBlock
          ;
externImplBlock: IMPL typeAbstraction? type_ FOR type_ LBRACE externMethod* RBRACE # externTraitImpl
               | IMPL typeAbstraction? type_ LBRACE externMethod* RBRACE            # externInherentImpl
               ;
externMethod: FN id typeAbstraction? functionArgs ARROW type_;

scopeBlock: SCOPE typeAbstraction functionArgs? LBRACE source* RBRACE;

traitDecl: TRAIT id typeAbstraction? LBRACE traitMethod* RBRACE;
traitMethod: FN id typeAbstraction? functionArgs ARROW type_;

implBlock: IMPL typeAbstraction? type_ FOR type_ LBRACE functionNoExport* RBRACE # traitImpl
         | IMPL typeAbstraction? type_ LBRACE functionNoExport* RBRACE            # inherentImpl
         ;


declNoExport: declNoTerm
            | DECL termDecl
            | PUB termDecl
            ;

functionNoExport: FN id typeAbstraction? functionArgs ARROW type_ blockExpr;

functionArgs: LPAREN (arg (COMMA arg)*)? RPAREN;
arg: IDENTIFIER COLON type_;

// Decl (for annotations)
decl: PUB unexportedDecl
    | unexportedDecl
    ;

unexportedDecl: termDecl
              | typeDecl
              ;

declNoTerm: PUB typeDecl
          | typeDecl
          ;

termDecl: id COLON type_;

typeDecl: TYPE id typeAbstraction? (ASSIGN type_)?;

typeAbstraction: LBRACKET boundedTvar (COMMA boundedTvar)* RBRACKET;
boundedTvar: tvar (COLON traitBound)?;
tvar: SINGLE_QUOTE IDENTIFIER;
traitBound: type_ (PLUS type_)*;

// Types
type_: forallType;

forallType: FORALL typeAbstraction functionType
          | functionType
          ;

functionType: ptrType (ARROW functionType)?
            ;

ptrType: AMP ptrType
       | appType
       ;

appType: appType primaryType
       | primaryType
       ;

primaryType: arrayType
           | structType
           | tupleType
           | variantType
           | regionPtrType
           | SINGLE_QUOTE IDENTIFIER
           | id
           ;

regionPtrType: (SINGLE_QUOTE IDENTIFIER | IDENTIFIER) DOT IDENTIFIER;

arrayType: LBRACKET type_ (COMMA MINUS? INT_LITERAL)? RBRACKET;

structType: STRUCT LBRACE (fields (COMMA?) )? RBRACE;
fields: field (COMMA field)*;
field: id COLON type_;

tupleType: LPAREN (type_ (COMMA type_)*)? RPAREN;

variantType: VARIANT LBRACE (tags (COMMA?) )? RBRACE;
tags: tag (COMMA tag)*;
tag: id type_?;

// Expressions
expression: expressionWithoutBlock
          | expressionWithBlock
          ;

expressionWithoutBlock: assignTerm
                      | operatorExpr
                      | returnTerm
                      | breakTerm
                      | continueTerm
                      ;

expressionWithBlock: blockExpr
                   | ifTerm
                   | forTerm
                   | lambdaTerm
                   | matchTerm
                   | regionTerm
                   ;

assignLhs: id (DOT (IDENTIFIER | INT_LITERAL))*
         | MUL primaryExpr
         | LPAREN MUL primaryExpr RPAREN (DOT (IDENTIFIER | INT_LITERAL))*
         | tupleExpr
         ;

assignTerm: assignLhs LARROW expression;

returnTerm: RETURN expressionWithoutBlock;

breakTerm: BREAK;

continueTerm: CONTINUE;

ifTerm: IF expressionWithoutBlock blockExpr (ELSE (blockExpr | ifTerm))?;

forTerm: FOR pattern IN expressionWithoutBlock blockExpr # forInTerm
       | FOR expressionWithoutBlock? blockExpr           # forCondTerm
       ;

captureList: LBRACKET captureItem (COMMA captureItem)* RBRACKET;
captureItem: AMP? IDENTIFIER;
lambdaArg: IDENTIFIER (COLON type_)?;
lambdaArgs: LPAREN (lambdaArg (COMMA lambdaArg)*)? RPAREN;
lambdaTerm: FN typeAbstraction? captureList? lambdaArgs blockExpr;

matchTerm: MATCH expression LBRACE matchArms (COMMA?) RBRACE     # matchExprTerm
         | MATCH LBRACE condMatchArms (COMMA?) RBRACE            # matchCondTerm
         ;
matchArms: matchArm (COMMA matchArm)*;
matchArm: id pattern? FAT_ARROW expression;
condMatchArms: condMatchArm (COMMA condMatchArm)*;
condMatchArm: expression FAT_ARROW expression;

pattern: AMP? IDENTIFIER
       | LPAREN pattern (COMMA pattern)+ RPAREN
       | LBRACE structPatField (COMMA structPatField)* COMMA? RBRACE
       ;

structPatField: IDENTIFIER COLON pattern
              | AMP? IDENTIFIER
              ;

regionTerm: REGION IDENTIFIER COLON IDENTIFIER blockExpr                  # lexicalRegionTerm
          | SYNC REGION IDENTIFIER COLON IDENTIFIER captureList? blockExpr # syncRegionTerm
          ;

blockExpr: LBRACE blockStatements RBRACE;
blockStatements: statements expressionWithoutBlock?
               | expressionWithoutBlock
               ;
statements: statement+;
statement: letStatement
         | expressionStatement
         ;

letStatement: LET pattern (COLON type_)? ASSIGN expression SEMI;

expressionStatement: expressionWithoutBlock SEMI
                   | expressionWithBlock SEMI?
                   ;

// Operators
operatorExpr: applicativeExpr                                                       # opApplicative
            | op=(NOT | MINUS) typeApplicativeArgs? operatorExpr                    # opUnary
            | operatorExpr op=(MUL | DIV | MOD) typeApplicativeArgs? operatorExpr   # opBinary
            | operatorExpr op=(PLUS | MINUS) typeApplicativeArgs? operatorExpr      # opBinary
            | operatorExpr op=(GT | GE | LT | LE) typeApplicativeArgs? operatorExpr # opBinary
            | operatorExpr op=(NE | EQ) typeApplicativeArgs? operatorExpr           # opBinary
            | operatorExpr IS id pattern?                                           # opIs
            | operatorExpr op=AND operatorExpr                                      # opBinary
            | operatorExpr op=OR operatorExpr                                       # opBinary
            ;

applicativeExpr: applicativeExpr basePrimaryExpr
               | applicativeExpr QUESTION
               | typeApplicativeExpr
               ;

typeApplicativeExpr: primaryExpr typeApplicativeArgs
                   | primaryExpr
                   ;

typeApplicativeArgs: LBRACKET type_ (COMMA type_)* RBRACKET;

basePrimaryExpr: AMP projectionExpr
               | projectionExpr
               | INT_LITERAL
               | FLOAT_LITERAL
               ;

primaryExpr: MUL primaryExpr
           | basePrimaryExpr
           ;

projectionExpr: projectionExpr DOT INT_LITERAL
              | projectionExpr DOT IDENTIFIER
              | derefExpr
              ;

derefExpr: injectionExpr
         | RUNE_LITERAL
         | STRING_LITERAL
         | structExpr
         | parenExpr
         | varExpr
         ;

parenExpr: LPAREN (expression (COMMA expression)*)? RPAREN;

injectionExpr: VARIANT LBRACE type_ labelValue RBRACE;

structExpr: STRUCT type_? LBRACE (labelValues (COMMA?))? RBRACE;

labelValues: labelValue (COMMA labelValue)*;
labelValue: id ASSIGN expression
          | INT_LITERAL ASSIGN expression
          ;

tupleExpr: LPAREN RPAREN
         | LPAREN tupleExprArgs RPAREN
         ;
tupleExprArgs: expression (COMMA expression)+;

varExpr: id;

id: idTokens
  | LPAREN ( OR | AND | NE | EQ | GT | GE | LT | LE | PLUS | MINUS | MUL | DIV | MOD | NOT ) RPAREN
  ;

idTokens: IDENTIFIER (DOUBLE_COLON IDENTIFIER)*;

// Lexer rules
WORKSPACE: 'workspace';
PACKAGES: 'packages';
PREFIX: 'prefix';
MODULE: 'module';
IMPLEMENTS: 'implements';
IMPORTS: 'imports';
IMPLS: 'impls';
FLAGS: 'flags';
IN: 'in';
PUB: 'pub';
DECL: 'decl';
FN: 'fn';
TYPE: 'type';
FORALL: 'forall';
STRUCT: 'struct';
VARIANT: 'variant';
MATCH: 'match';
IS: 'is';
REGION: 'region';
SYNC: 'sync';
SCOPE: 'scope';
LET: 'let';
RETURN: 'return';
IF: 'if';
ELSE: 'else';
FOR: 'for';
BREAK: 'break';
CONTINUE: 'continue';
TRAIT: 'trait';
IMPL: 'impl';
EXTERN: 'extern';


DOUBLE_COLON: '::';
ARROW: '->';
FAT_ARROW: '=>';
LARROW: '<-';
OR: '||';
AND: '&&';
NE: '!=';
EQ: '==';
GE: '>=';
LE: '<=';
GT: '>';
LT: '<';
PLUS: '+';
MINUS: '-';
MUL: '*';
DIV: '/';
MOD: '%';
NOT: '!';
AMP: '&';
DOT: '.';
ASSIGN: '=';
COMMA: ',';
SEMI: ';';
COLON: ':';
LBRACE: '{';
RBRACE: '}';
LPAREN: '(';
RPAREN: ')';
LBRACKET: '[';
RBRACKET: ']';
SINGLE_QUOTE: '\'';
QUESTION: '?';

IDENTIFIER: [a-zA-Z_][a-zA-Z0-9_]*;
INT_LITERAL: [0-9]+ | '0x' [0-9a-fA-F]+;
FLOAT_LITERAL: [0-9]+ '.' [0-9]+;
RUNE_LITERAL: '\'' ( ~['\\\r\n] | '\\' . ) '\'';
STRING_LITERAL: '"' ( ~["\\\r\n] | '\\' . )* '"';
RAW_STRING_LITERAL: '`' ~[`]* '`';
UNTERMINATED_RUNE_LITERAL: '\'' '\\' ( ~['\\] | '\\' . )*
                         | '\'' ~[a-zA-Z_'\\] ( ~['\\] | '\\' . )*
                         ;
UNTERMINATED_STRING_LITERAL: '"' ( ~["\\] | '\\' . )*;
UNTERMINATED_RAW_STRING_LITERAL: '`' ~[`]*;
UNTERMINATED_BLOCK_COMMENT: '/*' ( ~[*] | '*'+ ~[*/] )* '*'* ;


WS: [ \t\r\n]+ -> skip;
LINE_COMMENT: '//' ~[\r\n]* -> skip;
BLOCK_COMMENT: '/*' .*? '*/' -> skip;
