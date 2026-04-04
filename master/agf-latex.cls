\def\myClassName{../master/agf-latex}
\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{\myClassName}[2026/04/02 LaTeX document class for UNIS AGF reports]

%%%%%%%%%%%%%%%%%%%
% Debug mode flag %
%%%%%%%%%%%%%%%%%%%
\newif\ifMyDebugMode
\MyDebugModefalse
% Flag will be automatically set when [debug] option is processed

%%%%%%%%%%%%%%%%%%%%%%%%%%
% Default Page Geometry  %
%%%%%%%%%%%%%%%%%%%%%%%%%%
% Set explicit default geometry to ensure consistent page layout
% This ensures backreferences point to correct positions
\PassOptionsToPackage{%
	a4paper,
	left=25mm,
	right=25mm,
	top=25mm,
	bottom=25mm,
	marginparwidth=52.5mm,
	marginparsep=10mm
}{geometry}

%%%%%%%%%%%%%%%%%%%%%%%%%%
% Document class options %
%%%%%%%%%%%%%%%%%%%%%%%%%%
\def\@@ptsize{12pt}
\PassOptionsToPackage{colorlinks=true}{hyperref}

\DeclareOption{onecolumn}{\OptionNotUsed}
\DeclareOption{twocolumn}{\OptionNotUsed}
\DeclareOption{oneside}{}
\DeclareOption{twoside}{}

\DeclareOption{11pt}{\def\@@ptsize{11pt}}
\DeclareOption{12pt}{\def\@@ptsize{12pt}}

\DeclareOption{demo}{
	\PassOptionsToPackage{demo}{graphicx}
	}
\DeclareOption{working}{
%	\linenumbers
	\PassOptionsToPackage{backref=true}{biblatex}
	\PassOptionsToPackage{stamp}{draftwatermark}
	}
\DeclareOption{debug}{
	% Set debug mode flag for showkeys
	\MyDebugModetrue
	% Enlarge margins for annotations and show margin labels for debugging references
	% Can be combined with working: [working, debug] or [debug, working]
	% Original values: +5cm to paperwidth (210→260mm), +2.5cm to marginparwidth
	\PassOptionsToPackage{
		paperwidth=260mm,
		marginparwidth=105mm,
		hoffset=25mm
	}{geometry}
	}
\DeclareOption{print}{
	\PassOptionsToPackage{hidelinks}{hyperref}
%	\PassOptionsToPackage{nostamp}{draftwatermark}
	}
\DeclareOption{final}{
	\PassOptionsToPackage{disable}{todonotes}
	\PassOptionsToPackage{final}{showkeys}
	\PassOptionsToPackage{backref=false}{biblatex}
	\PassOptionsToPackage{nostamp}{draftwatermark}
	}

\DeclareOption{red}{\renewcommand{\headlinecolor}{\color{slcolor}}}
%=========================
%\DeclareOption*{\PassOptionsToClass{\CurrentOption}{scrreprt}}
\ProcessOptions\relax
%%%%%%%%%%%%%%%%%%%%%%%%%%

% Base class for this template
\LoadClass[\@@ptsize, cleardoublepage=empty]{scrreprt}

%\KOMAoptions{DIV=9}


%%%%%%%%%%%%%%%%%
% Draft options %
%%%%%%%%%%%%%%%%%
\RequirePackage[]{draftwatermark}
% set options for watermark
\SetWatermarkText{\MakeUppercase{Draft}}
\SetWatermarkScale{1.2}
\SetWatermarkColor[gray]{0.9}
% \SetWatermarkColor{red!50}
\SetWatermarkAngle{45}	
%================
\RequirePackage[switch, modulo]{lineno}
% set options for line numbering
\modulolinenumbers[2]
\renewcommand\thelinenumber{\color{red}\arabic{linenumber}}
\makeatletter
\newif\iflineno
\@ifclasswith{\myClassName}{working}{
%	\linenumbers
	\linenotrue
}{}
\makeatother
%%%%%%%%%%%%%%%%%


%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Bibliography & Citation %
%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Bibliography & Citation %
%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Bibliography backend: bibtex8 (handled internally by Tectonic — no external tool, no version mismatch)
% Note: biber is incompatible with Tectonic's bundled biblatex version.
% Backreferences controlled via [working] and [final] document class options below
\RequirePackage[
	backend=bibtex8,
	bibencoding=utf8,
	citestyle=authoryear,
	dashed=false,
	defernumbers=true,
	doi=true,
	giveninits=true,
%	heading=subbibnumbered,
	isbn=false,
	maxcitenames=2,
	maxbibnames=40,
	refsegment=chapter,
	style=authoryear,
	%style=numeric,
	uniquename=false,
	uniquelist=false,
	useprefix=true,
	url=true,
	urldate=short
]{biblatex}
% Bibliography customization: Uses author-year style with custom parencite and footcite
% See implementation below for citation command modifications
%https://tex.stackexchange.com/questions/130228/two-styles-in-biblatex-with-textcite-author-year-and-author-year/130257#130257
%==============================================
% adjust parencite to have a comma in between
\DeclareCiteCommand{\myparencite}[\mkbibparens]
{\usebibmacro{prenote}}
{%
	\def\nameyeardelim{\addcomma\addspace}%
	\usebibmacro{citeindex}%
	\usebibmacro{cite}%
	\def\nameyeardelim{\addspace}%
}
{\multicitedelim}
{\usebibmacro{postnote}}
\renewcommand{\parencite}{\myparencite}
% Ensure standard \cite command also creates proper anchors for backreferences
\DeclareCiteCommand{\cite}
{\usebibmacro{prenote}}
{%
    \usebibmacro{citeindex}%
    \usebibmacro{cite}%
}
{\multicitedelim}
{\usebibmacro{postnote}}
%==============================================
% adjust footcite
\DeclareCiteCommand{\myfootcite}[\mkbibfootnote] 
{\usebibmacro{prenote}}                                 
{%
	\usebibmacro{citeindex}%
	\setunit{\addnbspace}
	\printnames{labelname}%
	\addcomma%
	\printfield{year}%
	\setunit{\labelnamepunct}%
	\printfield[citetitle]{title}%
}
{\addsemicolon\space}
{\usebibmacro{postnote}}
\renewcommand{\footcite}{\myfootcite}
%==============================================
% Bib properties
\renewcommand{\UrlFont}{\footnotesize}
\renewcommand*{\bibfont}{\small}
\renewbibmacro{in:}{}
\renewcommand{\labelnamepunct}{\addcolon\space}
\setlength\bibitemsep{1\itemsep}
\setlength\bibhang{25pt}
%\defbibheading{bibliography}{\section*{Bibliography}}
%==============================================
% Workaround: bibtex8 does not write \name{labelname} to .bbl
% (4x "You can't mess with entries here" at biblatex.bst:2148).
% Patch cite and textcite bibmacros to fall back to 'author' name
% list when labelname is absent, instead of showing the title.
\renewbibmacro*{cite}{%
  \iffieldundef{shorthand}
    {\ifthenelse{\ifnameundef{labelname}\OR\iffieldundef{labelyear}}
       {\ifnameundef{author}
          {\usebibmacro{cite:label}%
           \setunit{\printdelim{nonameyeardelim}}}
          {\printnames[labelname]{author}%
           \setunit{\printdelim{nameyeardelim}}}}
       {\printnames{labelname}%
        \setunit{\printdelim{nameyeardelim}}}%
     \usebibmacro{cite:labeldate+extradate}}
    {\usebibmacro{cite:shorthand}}}
\renewbibmacro*{textcite}{%
  \ifnameundef{labelname}
    {\ifnameundef{author}
       {\iffieldundef{shorthand}
          {\usebibmacro{cite:label}%
           \setunit{%
             \global\booltrue{cbx:parens}%
             \printdelim{nonameyeardelim}\bibopenparen}%
           \ifnumequal{\value{citecount}}{1}
             {\usebibmacro{prenote}}
             {}%
           \usebibmacro{cite:labeldate+extradate}}
          {\usebibmacro{cite:shorthand}}}
       {\printnames[labelname]{author}%
        \setunit{%
          \global\booltrue{cbx:parens}%
          \printdelim{nameyeardelim}\bibopenparen}%
        \ifnumequal{\value{citecount}}{1}
          {\usebibmacro{prenote}}
          {}%
        \usebibmacro{citeyear}}}
    {\printnames{labelname}%
     \setunit{%
       \global\booltrue{cbx:parens}%
       \printdelim{nameyeardelim}\bibopenparen}%
     \ifnumequal{\value{citecount}}{1}
       {\usebibmacro{prenote}}
       {}%
     \usebibmacro{citeyear}}}
%%%%%%%%%%%%%%%%%%%%%%%%%%%



%%%%%%%%%%%%%%%%%%%%%%%%%
% Floating environments %
%%%%%%%%%%%%%%%%%%%%%%%%%
\RequirePackage{floatrow}
\floatsetup[figure]{style=plain}
\floatsetup[table]{style=plaintop}

\RequirePackage{sansmath}
\DeclareCaptionFont{sansmath}{\sansmath}

\RequirePackage{caption}
\captionsetup{
	format=plain, 				% hang, plain
	labelformat=simple,			% default, empty, simple, brace, parens
	labelfont={bf,up}, 
	labelsep=colon,				% none, colon, period, space, quad, newline, endash
	textformat=simple, 			% empty, simple, period
	justification=justified,	% text alignment: justified, centering, centerlast, centerfirst, raggedright, raggedleft
	margin=5mm,
	font={footnotesize, sf, sansmath}, 					% bf, it, up
	labelfont={bf},
	textfont={sf,sansmath},
%	textfont=up,
	skip=5mm, 					% spacing between captions and content of the environment
%	singlelinecheck=false 		% set automatic text centering on/off
}

\RequirePackage{subcaption}		% enables depiction of several images amongst each other (\subcaptionbox)
\RequirePackage{placeins}		% contains \FloatBarrier
%%%%%%%%%%%%%%%%%%%%%%%%%



%%%%%%%%%%%%%%
% Pagestyles %
%%%%%%%%%%%%%%
\RequirePackage[automark, headsepline]{scrlayer-scrpage}
\clearpairofpagestyles
\lehead{\footnotesize\headmark}
\rohead{\footnotesize\headmark}
\cfoot[\pagemark]{\pagemark}
\pagestyle{scrheadings}
%%%%%%%%%%%%%%



%%%%%%%%%%%%%%%%%%%%
% Title formatting %
%%%%%%%%%%%%%%%%%%%%
% =================================
%\makeatletter
%\renewcommand\paragraph{\@startsection{paragraph}{4}{\z@}%
%	{-3.25ex\@plus -1ex \@minus -.2ex}%
%	{1.5ex \@plus .2ex}%
%	{\normalfont\normalsize\bfseries}}
%\makeatother
% =================================
\setlength{\parindent}{0pt}
\setlength{\parskip}{3ex}

\linespread{1.075}
%===================
% Set spaces before and after
\RedeclareSectionCommand[
	beforeskip=0pt, 
	afterskip=3\baselineskip
	]{chapter}
\RedeclareSectionCommand[
	beforeskip=1.5\baselineskip, 
	afterskip=1\baselineskip
	]{section}
\RedeclareSectionCommand[
	beforeskip=1\baselineskip, 
	afterskip=0.5\baselineskip
	]{subsection}
\RedeclareSectionCommand[
	beforeskip=0.5\baselineskip,
	afterskip=1pt,
	]{paragraph}
%===================
% Change appearance of the chapter
\KOMAoption{chapterprefix}{true}
\setkomafont{chapterprefix}{\normalsize\mdseries}
\setkomafont{chapter}{\LARGE\normalfont\bfseries}
\renewcommand*{\chapterformat}{%
	\MakeUppercase{\chapappifchapterprefix{\nobreakspace}\thechapter}%
	\IfUsePrefixLine{%
		\par\nobreak\vspace{-\parskip}\vspace{-.6\baselineskip}%
		\rule{0.9\textwidth}{.5pt}%
	}{\enskip}%
}
%===================
% Change numbering
%\renewcommand\thechapter{\Roman{chapter}} 			% Roman numerals for chapters
%\renewcommand*\thesubsubsection{\thesubsection\,\alph{subsubsection}}
%%%%%%%%%%%%%%%%%%%%

\RequirePackage[norsk,english]{babel}
\RequirePackage{blindtext}

\RequirePackage[defaultlines=3,all]{nowidow}
%\clubpenalties 	3 10000 150 0 	% unterbindet Schusterjungen
%\widowpenalties 3 10000 150 0 		% unterbindet Hurenkinder
\displaywidowpenalty = 10000
