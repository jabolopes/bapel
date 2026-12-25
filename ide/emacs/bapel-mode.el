;;; bapel-mode.el --- Major mode for editing Bapel source files -*- lexical-binding: t; -*-

;; Author: Bapel contributors
;; Keywords: languages, bapel
;; Package-Requires: ((emacs "26.1"))

;;; Commentary:
;;
;; Major mode for the Bapel programming language (.bpl files).
;; Derives from `rust-mode' when available (for indentation, comments,
;; and lifetime/char-literal syntax propertization), and falls back to
;; `prog-mode' otherwise.
;;
;; Installation:
;;   (add-to-list 'load-path "/path/to/bapel/ide/emacs")
;;   (require 'bapel-mode)

;;; Code:

(defgroup bapel nil
  "Major mode for editing Bapel code."
  :group 'languages
  :prefix "bapel-")

(defcustom bapel-indent-offset 2
  "Number of spaces for each indentation step in `bapel-mode'."
  :type 'integer
  :safe #'integerp
  :group 'bapel)

(defconst bapel--keywords
  '("workspace" "packages" "prefix" "module" "implements" "imports" "impls"
    "flags" "in" "pub" "decl" "fn" "type" "forall" "struct" "variant"
    "match" "is" "region" "scope" "let" "return" "if" "else" "for"
    "break" "continue" "trait" "impl" "extern")
  "Bapel language keywords.")

(defconst bapel--builtin-types
  '("bool" "i8" "i16" "i32" "i64" "f32" "f64" "void"
    "Region" "Static" "Global" "RegionHandle" "RegionPtr" "RegionMutPtr"
    "Ptr" "String" "Self" "Optional" "Result" "Vec" "Map" "Set"
    "Slice" "MutSlice" "StringBuilder" "Range")
  "Bapel built-in and core types.")

(defconst bapel--constants
  '("true" "false")
  "Bapel built-in constants.")

(defconst bapel-font-lock-keywords
  `(
    ;; Keywords
    (,(regexp-opt bapel--keywords 'symbols) . font-lock-keyword-face)
    ;; Built-in constants
    (,(regexp-opt bapel--constants 'symbols) . font-lock-constant-face)
    ;; Built-in types
    (,(regexp-opt bapel--builtin-types 'symbols) . font-lock-type-face)
    ;; Function definitions: fn name
    ("\\_<fn\\_>\\s-+\\([a-zA-Z_][a-zA-Z0-9_]*\\)"
     1 font-lock-function-name-face)
    ;; Type and trait definitions: type Name / trait Name
    ("\\_<\\(?:type\\|trait\\)\\_>\\s-+\\([a-zA-Z_][a-zA-Z0-9_]*\\)"
     1 font-lock-type-face)
    ;; Type and region variables: 'a, 'm, 'r, 'dst
    ("'[a-zA-Z_][a-zA-Z0-9_]*\\b" . font-lock-preprocessor-face)
    ;; PascalCase type identifiers
    ("\\_<[A-Z][a-zA-Z0-9_]*\\_>" . font-lock-type-face)
    ;; Module / namespace qualifiers: foo::bar
    ("\\([a-zA-Z_][a-zA-Z0-9_]*\\)::" 1 font-lock-constant-face)
    ;; Assignment and arrow operators
    ("\\(<-\\|=>\\|->\\)" . font-lock-builtin-face))
  "Font-lock keyword specifications for `bapel-mode'.")

(defvar bapel-mode-syntax-table
  (let ((table (make-syntax-table)))
    ;; C/Rust-style comments: // and /* ... */
    (modify-syntax-entry ?/ ". 124b" table)
    (modify-syntax-entry ?* ". 23n" table)
    (modify-syntax-entry ?\n "> b" table)
    ;; Strings
    (modify-syntax-entry ?\" "\"" table)
    (modify-syntax-entry ?\\ "\\" table)
    ;; Treat ' as punctuation so 'a / 'm region vars don't open strings
    (modify-syntax-entry ?' "." table)
    ;; Underscore is part of symbols/identifiers
    (modify-syntax-entry ?_ "_" table)
    table)
  "Syntax table for `bapel-mode' when `rust-mode' is not available.")

(defun bapel--setup-buffer ()
  "Configure buffer-local settings for `bapel-mode'."
  (setq-local indent-tabs-mode nil)
  (setq-local tab-width bapel-indent-offset)
  (setq-local comment-start "// ")
  (setq-local comment-end "")
  (setq-local comment-start-skip "//+\\s-*\\|/\\*+\\s-*")
  (setq-local font-lock-defaults '(bapel-font-lock-keywords))
  (when (boundp 'rust-indent-offset)
    (setq-local rust-indent-offset bapel-indent-offset)))

(if (require 'rust-mode nil t)
    (define-derived-mode bapel-mode rust-mode "Bapel"
      "Major mode for editing Bapel source files (derived from `rust-mode')."
      (bapel--setup-buffer))
  (define-derived-mode bapel-mode prog-mode "Bapel"
    "Major mode for editing Bapel source files."
    :syntax-table bapel-mode-syntax-table
    (bapel--setup-buffer)))

;;;###autoload
(add-to-list 'auto-mode-alist '("\\.bpl\\'" . bapel-mode))

(provide 'bapel-mode)

;;; bapel-mode.el ends here
