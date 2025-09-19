;;; cursor-agent.el --- Emacs integration for Cursor Agent CLI -*- lexical-binding: t; -*-

;; Copyright (C) 2025

;; Author: Paul Huang  <paulleehuang@protonmail.com>
;; Version: 0.1.0
;; Package-Requires: ((emacs "25.1"))
;; Keywords: tools, ai, cursor, agent
;; URL: https://github.com/polhuang/cursor-agent.el

;; This file is not part of GNU Emacs.

;; This program is free software; you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.

;;; Commentary:

;; cursor-agent.el provides Emacs integration for the Cursor Agent CLI.
;; It allows you to send regions, buffers, or project files to the Cursor Agent
;; with instructions, review the resulting unified diffs, and apply changes
;; selectively through a dedicated patch review buffer.

;; Main commands:
;; - `cursor-agent-edit': Send context to Cursor Agent with instruction
;; - `cursor-agent-retry': Re-run last context with new instruction
;; - `cursor-agent-apply': Apply current patch
;; - `cursor-agent-abort': Discard current patch

;;; Code:

(require 'cl-lib)

;;; Customization

(defgroup cursor-agent nil
  "Emacs integration for Cursor Agent CLI."
  :group 'tools
  :prefix "cursor-agent-")

(defcustom cursor-agent-cli-path "cursor"
  "Path to the Cursor CLI executable."
  :type 'string
  :group 'cursor-agent)

(defcustom cursor-agent-default-model nil
  "Default model to use for Cursor Agent.
If nil, uses the CLI default."
  :type '(choice (const :tag "CLI Default" nil)
                 (string :tag "Model Name"))
  :group 'cursor-agent)

(defcustom cursor-agent-profile nil
  "Default profile to use for Cursor Agent.
If nil, uses the CLI default."
  :type '(choice (const :tag "CLI Default" nil)
                 (string :tag "Profile Name"))
  :group 'cursor-agent)

(defcustom cursor-agent-rules-dir nil
  "Directory containing Cursor Agent rules.
If nil, uses the CLI default."
  :type '(choice (const :tag "CLI Default" nil)
                 (directory :tag "Rules Directory"))
  :group 'cursor-agent)

(defcustom cursor-agent-timeout-seconds 300
  "Timeout in seconds for Cursor Agent CLI operations."
  :type 'integer
  :group 'cursor-agent)

(defcustom cursor-agent-large-patch-confirm-lines 100
  "Prompt for confirmation when applying patches with more than this many lines."
  :type 'integer
  :group 'cursor-agent)

;;; Variables

(defvar cursor-agent--last-context nil
  "Files or context from the last Cursor Agent run.")

(defvar cursor-agent--last-instruction nil
  "Instruction from the last Cursor Agent run.")

(defvar-local cursor-agent--patch-path nil
  "Path to the current patch file.")

;;; Utility Functions

(defun cursor-agent--project-root ()
  "Find the project root directory.
Uses `project.el' if available, falls back to `vc-root-dir'."
  (or (when (fboundp 'project-current)
        (when-let ((pr (project-current)))
          (if (fboundp 'project-root)
              (project-root pr)
            (car (project-roots pr)))))
      (vc-root-dir)
      default-directory))

(provide 'cursor-agent)
