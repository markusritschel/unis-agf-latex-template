# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- **Troubleshooting section in README.md**: New "Common Issues and Solutions" section covering:
  - File not found errors and path setup
  - Image inclusion and path resolution
  - Bibliography generation problems
  - Subinput path conventions
  - Appendix display issues
  - Draft watermark and line numbering control

### Changed
- **Standardized package declarations**: Changed `\usepackage` to `\RequirePackage` for consistency across all package loading (enumitem, multicol, multirow, hhline, colortbl, libertine)
- **Updated version information**: Set document class version date to 2026/04/02 in agf-latex.cls
- **Improved bibliography documentation**: Added clarifying comments about the bibtex8 backend and noted biber as a future improvement for better UTF-8 support
- **Added debug mode flag mechanism**: Created `\MyDebugMode` conditional flag for proper [debug] option handling in margin labels display

### Fixed
- **Margin labels (showkeys) now display correctly**: Fixed conditional loading of showkeys package when [debug] option is set by moving flag definition before DeclareOption blocks
- **Backreferences now work properly**: Restored original configuration where [working] option enables `backref=true` and [final] disables it
- **Backreferences point to correct positions**: Added explicit default geometry settings to ensure consistent page layout regardless of [debug] option status. Previously, backreferences would point to wrong positions without [debug] due to inconsistent geometry initialization

### Removed
- **Obsolete commented code from agf-latex.sty** (~40 lines):
  - Old inputenc/fontenc comments (superseded by fontspec + lualatex)
  - Alternative font options (MinionPro, Palatino, hfoldsty, Adobe Devanagari)
  - Extensive minted code highlighting setup (replaced with a brief note on enabling if needed)
  - Commented geometry parameters
  - Draft-only margin adjustment comments

### Improved
- **Comprehensive inline documentation** added to agf-latex.sty:
  - Documented the subfile and appendix redefinition section
  - Added docstring explaining `\addappendix` command behavior in subfile vs. master modes
  - Clarified `\printreferences` command purpose
  - Added note about code highlighting options for future users
  - Improved section headers with clearer descriptions

## Notes on Design Decisions

### Bibliography Backend and Backreferences
The template uses `bibtex8` backend (from 2008) for compatibility with the Tectonic environment. Backreferences (showing pages where citations occur) are controlled through document class options:
- **[working]** option: Enables `backref=true` for backreferences
- **[final]** option: Disables backreferences with `backref=false` for clean final versions

Full support for more advanced backreference features would require the modern `biber` backend, but `bibtex8` provides adequate support for basic page-number backreferences.

### Code Cleanup Philosophy
The cleanup focused on removing pre-2020 commented code and obsolete methods while preserving all functional code. Documentation comments were enhanced to help future contributors understand the template structure without needing external references.

### Testing and Validation
All changes have been verified to maintain backward compatibility. Both master document and student template formats compile successfully with the updated files.
