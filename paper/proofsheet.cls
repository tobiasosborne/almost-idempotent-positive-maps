% proofsheet.cls -- the paper's class: the press-proof grammar of the edition
% "Twice is almost once" (site/design/GRAMMAR.md, site/design/tokens.css) carried into a book of
% complete proofs. LuaLaTeX only. Trim 189 x 246 mm, as the edition.
%
% Inks, one meaning each (GRAMMAR.md section 2):
%   ink    all text; the proof as written
%   green  exact: what Lean checked (theorem names, the square status mark)
%   yellow where a theorem applies (only as a highlight under ink)
%   pink   errors and the defect eta (registration crosses only; never decoration)
% No other hue is used. Mathematics is set in ink.
\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{proofsheet}[2026/12/02 press-proof class for the complete proofs]
\LoadClass{article}
\RequirePackage{iftex}
\ifluatex\else\ClassError{proofsheet}{Compile with LuaLaTeX}{}\fi

% ---------------------------------------------------------------- page
\RequirePackage[paperwidth=189mm,paperheight=246mm,
  left=20mm,textwidth=114mm,marginparsep=7mm,marginparwidth=38mm,
  top=25mm,textheight=196mm,headheight=10pt,headsep=7mm,footskip=11mm]{geometry}
\RequirePackage{xcolor}
\definecolor{paper}{HTML}{F3F1EB}
\definecolor{ink}{HTML}{1C1B1A}
\definecolor{pink}{HTML}{EC4A7B}
\definecolor{pinktext}{HTML}{B5214F}
\definecolor{green}{HTML}{2AA65A}
\definecolor{greentext}{HTML}{17713B}
\definecolor{cyan}{HTML}{3FB2DC}
\definecolor{yellow}{HTML}{F6D21A}
\definecolor{rule}{HTML}{B9B4A9}
\definecolor{muted}{HTML}{4F4B46}
\pagecolor{paper}
\AtBeginDocument{\color{ink}}

% ---------------------------------------------------------------- type
\RequirePackage{amsmath,amssymb}
\RequirePackage{fontspec}
\RequirePackage[warnings-off={mathtools-colon,mathtools-overbracket}]{unicode-math}
\def\ps@fontdir{../site/design/fonts/}
\setmainfont{Commissioner-var.ttf}[Path=\ps@fontdir, Renderer=HarfBuzz,
  RawFeature={axis={wght=420,FLAR=0,VOLM=0}},
  BoldFont=Commissioner-var.ttf, BoldFeatures={RawFeature={axis={wght=600,FLAR=0,VOLM=0}}},
  ItalicFont=Commissioner-var.ttf, ItalicFeatures={RawFeature={axis={wght=420,slnt=-12,FLAR=0,VOLM=0}}},
  BoldItalicFont=Commissioner-var.ttf, BoldItalicFeatures={RawFeature={axis={wght=600,slnt=-12}}},
  Numbers=Lining]
\setsansfont{Commissioner-var.ttf}[Path=\ps@fontdir, Renderer=HarfBuzz,
  RawFeature={axis={wght=390}}, BoldFont=Commissioner-var.ttf,
  BoldFeatures={RawFeature={axis={wght=600}}}]
\setmonofont{CutiveMono-Regular.ttf}[Path=\ps@fontdir, Scale=1.04]
\newfontfamily\ps@semibold{Commissioner-var.ttf}[Path=\ps@fontdir, Renderer=HarfBuzz,
  RawFeature={axis={wght=560}}]
\newfontfamily\ps@titleface{Jost-var.ttf}[Path=\ps@fontdir, Renderer=HarfBuzz,
  RawFeature={axis={wght=560}}, LetterSpace=13]
\newfontfamily\ps@labelface{Jost-var.ttf}[Path=\ps@fontdir, Renderer=HarfBuzz,
  RawFeature={axis={wght=520}}, LetterSpace=11]
\newfontfamily\ps@num{CutiveMono-Regular.ttf}[Path=\ps@fontdir, Scale=1.04]
\setmathfont{NotoSansMath-Regular.ttf}[Path=\ps@fontdir]
% \mathrm, \operatorname and \text use the text face (Commissioner), as the edition does
\setmathrm{Commissioner-var.ttf}[Path=\ps@fontdir, Renderer=HarfBuzz, RawFeature={axis={wght=390}}]
\renewcommand\normalsize{\@setfontsize\normalsize{9.2pt}{13.2pt}%
  \abovedisplayskip 6pt plus 2pt minus 2pt\belowdisplayskip\abovedisplayskip
  \abovedisplayshortskip 3pt plus 1pt\belowdisplayshortskip\abovedisplayshortskip}
\renewcommand\small{\@setfontsize\small{8.3pt}{11.6pt}%
  \abovedisplayskip 4pt plus 2pt minus 1pt\belowdisplayskip\abovedisplayskip
  \abovedisplayshortskip 2pt plus 1pt\belowdisplayshortskip\abovedisplayshortskip}
\renewcommand\footnotesize{\@setfontsize\footnotesize{7.4pt}{10pt}}
\newcommand\railsize{\@setfontsize\railsize{7.2pt}{9.6pt}}
\newcommand\labelsize{\@setfontsize\labelsize{6.6pt}{9pt}}
\normalsize
\RequirePackage[protrusion=true,expansion=true,tracking=false]{microtype}
\setlength\parindent{0pt}
\setlength\parskip{6.6pt plus 1pt}% paragraphs by space: half a line
\emergencystretch 3em
\tolerance 1200
\widowpenalty 4000 \clubpenalty 4000
\raggedbottom

% a small label: the edition's rail and readout labels (letterspaced caps, Jost)
\newcommand\pslabel[1]{{\labelsize\ps@labelface\MakeUppercase{#1}}}
\newcommand\psnum[1]{{\ps@num #1}}
\newcommand\leanname[1]{{\color{greentext}\ps@semibold #1}}% a Lean declaration: green = exact
\newcommand\hl[1]{{\setlength\fboxsep{1.2pt}\colorbox{yellow}{\color{ink}#1}}}% where it applies
\newcommand\errtext[1]{{\color{pinktext}#1}}

% ---------------------------------------------------------------- hairlines and furniture
\RequirePackage{tikz}
\usetikzlibrary{arrows.meta,backgrounds}
\newcommand\hair{\par\noindent{\color{ink}\rule{\linewidth}{0.35pt}}\par}
\newcommand\railwidth{\dimexpr\textwidth+\marginparsep+\marginparwidth\relax}
\newcommand\widehair[1][ink]{\par\nointerlineskip\noindent
  \rlap{\color{#1}\rule{\railwidth}{0.35pt}}\par\nointerlineskip}
% registration crosses, printed twice: ink, and pink offset by \ps@regoffset on the diagonal.
% In this volume they register exactly (offset 0): the volume prints the proofs, not the defect.
% The cover sets the offset of the edition's worked example (eta = 0.0564).
\newlength\ps@regoffset \setlength\ps@regoffset{0pt}
\newcommand\ps@cross[2]{% centre x, centre y (from lower left)
  \begin{scope}[shift={(#1,#2)},line width=0.45pt]
    \begin{scope}[shift={(\ps@regoffset,-\ps@regoffset)},draw=pink]
      \draw (-3.6mm,0)--(3.6mm,0) (0,-3.6mm)--(0,3.6mm); \draw (0,0) circle (1.9mm);
    \end{scope}
    \begin{scope}[draw=ink]
      \draw (-3.6mm,0)--(3.6mm,0) (0,-3.6mm)--(0,3.6mm); \draw (0,0) circle (1.9mm);
    \end{scope}
  \end{scope}}
\AddToHook{shipout/background}{\put(0,-\paperheight){\begin{tikzpicture}[overlay]
  \ps@cross{8.5mm}{8.5mm}\ps@cross{\paperwidth-8.5mm}{8.5mm}%
  \ps@cross{8.5mm}{\paperheight-8.5mm}\ps@cross{\paperwidth-8.5mm}{\paperheight-8.5mm}%
  \end{tikzpicture}}}

% build information (written by build.sh)
\def\ps@commit{uncommitted}\def\ps@leancheck{}
\InputIfFileExists{build-info.tex}{}{}
\newcommand\slug{{\railsize\color{muted}built from \ps@commit\ \textperiodcentered\ %
  Lean check recorded \ps@leancheck\ \textperiodcentered\ propext, Classical.choice, Quot.sound}}

% running head: one hairline, short title left, division right; foot: slug and folio
\def\ps@shorttitle{}\def\ps@division{}
\newcommand\shorttitle[1]{\def\ps@shorttitle{#1}}
\def\ps@sheet{%
  \def\@oddhead{\rlap{\vbox to\headheight{\vss\hbox to\railwidth{\railsize\ps@shorttitle\hfil\ps@division}%
    \kern2.2pt\hbox{\color{ink}\rule{\railwidth}{0.35pt}}}}}%
  \def\@oddfoot{\rlap{\hbox to\railwidth{\slug\hfil{\railsize\ps@num\thepage}}}}%
  \let\@evenhead\@oddhead\let\@evenfoot\@oddfoot}
\def\ps@bare{\def\@oddhead{}\def\@oddfoot{\rlap{\hbox to\railwidth{\slug\hfil}}}%
  \let\@evenhead\@oddhead\let\@evenfoot\@oddfoot}
\pagestyle{sheet}

% ---------------------------------------------------------------- divisions and sections
% A division (\division) opens on a new page: wide hairline, number in Cutive Mono, title in
% Jost caps, a subtitle in Commissioner. Numbered 1, 2, ...; lemmas are numbered within it.
\newcounter{division}
\newcounter{lemma}[division]
\renewcommand\thelemma{\thedivision\ps@dot\arabic{lemma}}
% in the monospaced number face the full stop is drawn in close; elsewhere it is a full stop
\DeclareRobustCommand\ps@dot{\ifmmode.\else\ifx\f@family\ps@cutivefam\kern-.24em.\kern-.24em\else.\fi\fi}
\AtBeginDocument{{\ps@num\xdef\ps@cutivefam{\f@family}}}
\setcounter{secnumdepth}{0}
\newcommand\division[3][]{% [short] {title} {subtitle}
  \clearpage\refstepcounter{division}%
  \gdef\ps@division{\psnum{\thedivision}\enspace#2}%
  \phantomsection\addcontentsline{toc}{division}{\protect\divisionline{\thedivision}{#2}{#3}}%
  \vspace*{14mm}\widehair
  \vskip 5mm\noindent\hbox to\textwidth{\hbox to 9mm{\fontsize{12}{14}\ps@num\thedivision\hss}%
    {\fontsize{12}{14}\ps@titleface\MakeUppercase{#2}}\hfil}\par
  \ifx\relax#3\relax\else\vskip 2.5mm\noindent\hspace*{9mm}\parbox[t]{\dimexpr\textwidth-9mm}{\raggedright
    \fontsize{10.5}{14}\selectfont#3}\par\fi
  \vskip 9mm}
\newcommand\divisionstar[2]{% unnumbered division (front and back matter)
  \clearpage\gdef\ps@division{#1}%
  \phantomsection\addcontentsline{toc}{division}{\protect\divisionline{}{#1}{#2}}%
  \vspace*{14mm}\widehair
  \vskip 5mm\noindent\hspace*{9mm}{\fontsize{12}{14}\ps@titleface\MakeUppercase{#1}}\par
  \ifx\relax#2\relax\else\vskip 2.5mm\noindent\hspace*{9mm}\parbox[t]{\dimexpr\textwidth-9mm}{\raggedright
    \fontsize{10.5}{14}\selectfont#2}\par\fi
  \vskip 9mm}
% sections inside prose divisions: semibold, no number, a half-line above
\renewcommand\section{\@startsection{section}{1}{0pt}{12pt plus 3pt minus 2pt}{3pt}%
  {\normalsize\ps@semibold}}
\renewcommand\subsection{\@startsection{subsection}{2}{0pt}{8pt plus 2pt}{-0.6em}%
  {\normalsize\itshape}}
\renewcommand\paragraph{\@startsection{paragraph}{4}{0pt}{6pt}{-0.6em}{\normalsize\itshape}}

% ---------------------------------------------------------------- placeholders
% Prose still to be written. Set in muted ink inside a left hairline, labelled; never mistaken
% for text. The label says what is to come.
\newenvironment{placeholder}[1][to be written]{\par\vskip3pt
  \begingroup\leftskip 4mm\small\color{muted}%
  \noindent\llap{\color{pink}\vrule width0.8pt\hskip3.2mm}\pslabel{Placeholder \textendash\ #1}\par}
  {\par\endgroup\vskip3pt}

% ---------------------------------------------------------------- the margin rail
\RequirePackage{marginnote}
\renewcommand*{\marginfont}{\railsize\raggedright}
\newcommand\railitem[2]{\pslabel{#1}\par\nointerlineskip\vskip1.5pt #2\par\vskip4pt}
\newcommand\rail[1]{\marginnote{\hbox{\hskip-3.5mm{\color{ink}\vrule width0.35pt}\hskip3.2mm
  \vtop{\hsize\dimexpr\marginparwidth-1mm\relax\railsize\raggedright\parskip0pt
    \vskip-1.6ex\leavevmode#1\par\vskip-4pt}}}}
% a rail value at reading size (the edition's readout: small label above a value)
\newcommand\railvalue[1]{{\fontsize{10}{13}\selectfont#1}}

% ---------------------------------------------------------------- status marks
% ring (ink): proof reviewed on paper; green disc inside: formalised in Lean (module named);
% green square: the statement is a theorem of Main.lean, checked by the Lean kernel.
\newcommand\markring{\tikz[baseline=-0.6ex]\draw[ink,line width=0.5pt] (0,0) circle (1.9pt);}
\newcommand\markdisc{\tikz[baseline=-0.6ex]{\fill[green] (0,0) circle (1.25pt);
  \draw[ink,line width=0.5pt] (0,0) circle (1.9pt);}}
\newcommand\marksquare{\tikz[baseline=-0.6ex]\fill[green] (-1.9pt,-1.9pt) rectangle (1.9pt,1.9pt);}
\newcommand\markkey{\raggedright
  \noindent\hbox to 6mm{\markring\hss}reviewed on paper\par
  \noindent\hbox to 6mm{\markdisc\hss}reviewed on paper; a Lean module names it as its blueprint\par
  \noindent\hbox to 6mm{\marksquare\hss}reviewed on paper; its statement is a theorem checked in Lean\par}

% ---------------------------------------------------------------- route data
% \routelemma{id}{kind}{Lean modules}{Main.lean theorem}; kind: paper | both
\newcommand\ps@routelist{}
\newcommand\routelemma[4]{\expandafter\gdef\csname ps@kind@#1\endcsname{#2}%
  \g@addto@macro\ps@routelist{\ps@srcrow{#1}}%
  \expandafter\gdef\csname ps@lean@#1\endcsname{#3}%
  \expandafter\gdef\csname ps@main@#1\endcsname{#4}}

% ---------------------------------------------------------------- cross-references by node id
% Node files name other nodes as \texttt{<id>}. Inside the paper this becomes a linked
% "Lemma 6.2". Any other \texttt (file names, identifiers) is set in the number face.
\let\ps@origtexttt\texttt
\DeclareRobustCommand\texttt[1]{\ps@idref{#1}}
\def\ps@idref#1{%
  \ifcsname r@node:\detokenize{#1}\endcsname\hyperref[node:#1]{Lemma~\ref*{node:#1}}%
  \else\ifcsname ps@kind@\detokenize{#1}\endcsname Lemma~??%
  \else{\ps@num\ps@breakslash{#1}}\fi\fi}
% file paths may break after a slash
\newcommand\ps@breakslash[1]{\directlua{tex.sprint((string.gsub("\luaescapestring{\detokenize{#1}}",
  "/", "/\string\\allowbreak ")))}}

% ---------------------------------------------------------------- where the sources are
% one row per lemma of the route: number, source file, Lean modules naming it as blueprint
\newcommand\ps@srcrow[1]{\par\noindent\makebox[\textwidth][l]{%
  \hbox to 9mm{\ps@num\ref*{node:#1}\hss}%
  \hbox to 6mm{\ps@statusmarkshort{#1}\hss}%
  \hbox to 52mm{\ps@num\detokenize{#1}.tex\hss}%
  \parbox[t]{\dimexpr\textwidth+\marginparsep+\marginparwidth-67mm\relax}{\raggedright
    \strut\csname ps@lean@#1\endcsname\strut}}\par}
\newcommand\sourcetable{\begingroup\railsize\setlength\parskip{1.2pt}\ps@routelist\endgroup}

% ---------------------------------------------------------------- the lemma (one node)
\newif\ifps@innode
\newcommand\ps@nodehead[4]{% id, title, status, depends-on (from the node file)
  \par\addvspace{16pt plus 6pt}\penalty-200
  \needspace{8\baselineskip}%
  \refstepcounter{lemma}\label{node:#1}%
  \addcontentsline{toc}{lemma}{\protect\lemmaline{\thelemma}{#2}{#1}}%
  \def\ps@thisid{#1}%
  \@ifundefined{ps@kind@#1}{\ClassWarning{proofsheet}{node #1 not in route.tex}}{}%
  \def\ps@acc{#3}\def\ps@acceptedword{accepted}%
  \ifx\ps@acc\ps@acceptedword\else\ClassWarning{proofsheet}{node #1 has status '#3'}\fi
  \hair\nointerlineskip\vskip4pt
  \noindent\rail{%
    \railitem{Status}{\ps@statusmark{#1}}%
    \railitem{Uses}{#4}}%
  {\pslabel{Lemma}\enspace\psnum{\thelemma}}\par\nointerlineskip\vskip3pt
  \noindent{\fontsize{10.4}{13.6}\ps@semibold #2}\par\vskip2pt}
\def\ps@paperword{paper}\def\ps@bothword{both}\let\ps@m\@empty
\newcommand\ps@statusmark[1]{%
  \expandafter\let\expandafter\ps@m\csname ps@main@#1\endcsname\expandafter\let\expandafter\ps@k\csname ps@kind@#1\endcsname%
  \ifx\ps@k\ps@bothword \markdisc\ reviewed on paper; Lean modules naming it:
    {\color{muted}\csname ps@lean@#1\endcsname}%
  \else \markring\ reviewed on paper; not formalised\fi
  \ifx\ps@m\@empty\else\par\vskip2pt\marksquare\ statement checked in Lean as
    \leanname{\csname ps@main@#1\endcsname}\fi}
\RequirePackage{needspace}

% statement: the lemma's claim, in ink at full size, with a left hairline of the column
\newenvironment{statement}{\par\vskip2pt\begingroup\leftskip0pt\relax}{\par\endgroup\vskip2pt}
\newenvironment{remark}[1][]{\par\vskip2pt\begingroup\small
  \noindent\pslabel{Remark}\ifx\relax#1\relax\else\ {\itshape #1}\fi\enspace\ignorespaces}%
  {\par\endgroup}
\newenvironment{defn}[1][]{\par\noindent\pslabel{Definition}\ifx\relax#1\relax\else\ #1\fi\enspace\ignorespaces}{\par}

% ---------------------------------------------------------------- Lamport structured proofs
% \step{level}{number} Claim. \pf Justification.
% Level k: the label hangs in a column of width \ps@stepw starting at (k-1)\ps@stepw; claim and
% justification start at k\ps@stepw. Every line inside a step of level k >= 2 carries a hairline
% at the left edge of each enclosing level (drawn by Lua as the lines are added to the page,
% display equations included), so the nesting reads as a tree. The justification is set one
% size smaller in muted ink: visibly subordinate to the claim it justifies.
\newlength\ps@stepw \setlength\ps@stepw{8.2mm}
\newattribute\ps@levelattr
\directlua{
  local attr = luatexbase.attributes["ps@levelattr"]
  local stepw = 0
  local bs = 0
  function proofsheet_set(w, b) stepw = w; bs = b end
  local RULE = node.id("rule")
  local function rules_for(box, lvl, shift)
    local head = box.head
    for j = 1, lvl - 1 do
      local x = (j - 1) * stepw + 65536 * 0.9 - (shift or 0)
      local k1 = node.new("kern"); k1.kern = x
      local r = node.new("rule"); r.width = 65536 * 0.4
      r.height = box.height + math.floor(bs * 0.62)
      r.depth = box.depth + math.floor(bs * 0.38)
      local k2 = node.new("kern"); k2.kern = -x - r.width
      k1.next = r; r.prev = k1; r.next = k2; k2.prev = r
      k2.next = head; if head then head.prev = k2 end
      head = k1
    end
    box.head = head
  end
  local IGNORE = -65536000
  local HLIST, VLIST = node.id("hlist"), node.id("vlist")
  local function interline(box, prevdepth)
    if prevdepth == nil or prevdepth <= IGNORE then return nil end
    local w, st, sh, sto, sho = tex.getglue("baselineskip")
    local d = w - prevdepth - box.height
    local g
    if d < tex.lineskiplimit then
      g = node.new("glue", 1)
      local lw, lst, lsh, lsto, lsho = tex.getglue("lineskip")
      node.setglue(g, lw, lst, lsh, lsto, lsho)
    else
      g = node.new("glue", 2)
      node.setglue(g, d, st, sh, sto, sho)
    end
    return g
  end
  luatexbase.add_to_callback("append_to_vlist_filter", function(box, loc, prevdepth, mirrored)
    if not box then return nil, prevdepth end
    local lvl = tex.attribute[attr]
    if (loc == "post_linebreak" or loc == "equation") and box.id == HLIST and lvl and lvl >= 2 then
      rules_for(box, lvl, box.shift)
    end
    local head = box
    if box.id == HLIST or box.id == VLIST then
      local g = interline(box, prevdepth)
      if g then g.next = box; box.prev = g; head = g end
      local tail = node.tail(box)
      return head, (tail.id == HLIST or tail.id == VLIST) and tail.depth or IGNORE
    end
    return head, prevdepth
  end, "proofsheet.stephairlines")
}
\newif\ifps@instep
\newcount\ps@lvl
\newcommand\ps@endstep{\ifps@instep\par\fi}
\newcommand\ps@step[2]{\par
  \ps@lvl=#1\relax
  \ifnum\ps@lvl=1 \addvspace{4pt}\else\addvspace{1.5pt}\fi
  \global\ps@insteptrue
  \leftskip=\dimexpr\ps@lvl\ps@stepw\relax
  \ps@levelattr=\ps@lvl\relax
  \normalsize\color{ink}%
  \noindent\llap{\hbox to\ps@stepw{\ps@steplabel{#1}{#2}\hss}}\ignorespaces}
\newcommand\ps@steplabel[2]{\ps@stepbr{#1}{\ps@num\fontsize{9}{10}\selectfont#2}}
\newcommand\ps@stepbr[1]{{\fontsize{7.4}{10}\selectfont$\langle$\ps@num#1$\rangle$}}
\newcommand\ps@pf{\par\nointerlineskip\vskip1pt\small\color{muted}\noindent\ignorespaces}
\newcommand\ps@qedstep[1]{\ps@step{#1}{\kern1.2pt{\labelsize\ps@labelface QED}}}
\everydisplay\expandafter{\the\everydisplay\ps@displayindent}
\def\ps@displayindent{\ifdim\leftskip>0pt \displayindent=\leftskip
  \advance\displaywidth-\leftskip\fi}
\newenvironment{proof}[1][]{\par\vskip3pt\begingroup
  \noindent\pslabel{Proof}\par\nointerlineskip\vskip2pt\ignorespaces}
  {\par\endgroup\global\ps@instepfalse\ps@levelattr=\unsetattribute
  \leftskip0pt\vskip2pt}
% \loadnodemacros{file}: read nodes/macros.tex for its notation (\R, \norm, \BHsa, ...), skip
% its theorem declarations, then put this class's layout versions of \nodehead, \step, \pf,
% \qedstep in place. The node files themselves are read unchanged.
\newcommand\loadnodemacros[1]{\let\ps@savednt\newtheorem
  \def\newtheorem{\@ifstar\@gobbletwo\@gobbletwo}%
  \input{#1}\let\newtheorem\ps@savednt
  \let\nodehead\ps@nodehead\let\step\ps@step\let\pf\ps@pf\let\qedstep\ps@qedstep
  % with unicode-math, \mathbb takes an argument: brace the letters so that \dim_\R works
  \def\R{{\mathbb{R}}}\def\C{{\mathbb{C}}}\def\Hq{{\mathbb{H}}}\def\Oc{{\mathbb{O}}}}

% ---------------------------------------------------------------- contents
\newcommand\divisionline[3]{\hbox to 9mm{\ps@num#1\hss}{\ps@labelface\fontsize{7.6}{10}\selectfont
  \MakeUppercase{#2}}}
\renewcommand\l@section[2]{}\renewcommand\l@subsection[2]{}
\newcommand\lemmaline[3]{\hbox to 9mm{\hss}\hbox to 6mm{\ps@statusmarkshort{#3}\hss}%
  \hbox to 9mm{\ps@num\small#1\hss}#2}
\def\toclevel@division{0}\def\toclevel@lemma{1}
\newcommand\l@division[2]{\par\addvspace{6pt}{\color{rule}\hrule height0.35pt}\vskip3pt
  \noindent\hbox to\textwidth{#1\hfil\ps@num\small#2}\par}
\newcommand\l@lemma[2]{{\small\@dottedtocline{1}{0pt}{24mm}{#1}{{\ps@num#2}}}}
\renewcommand\@pnumwidth{7mm}\renewcommand\@tocrmarg{14mm}\renewcommand\@dotsep{3}
\renewcommand\tableofcontents{\begingroup\parskip0pt\@starttoc{toc}\endgroup}
\AtBeginDocument{\pdfstringdefDisableCommands{\def\divisionline#1#2#3{#1 #2}\def\lemmaline#1#2#3{#1 #2}}}
\newcommand\ps@statusmarkshort[1]{%
  \expandafter\let\expandafter\ps@m\csname ps@main@#1\endcsname\expandafter\let\expandafter\ps@k\csname ps@kind@#1\endcsname%
  \ifx\ps@m\@empty\ifx\ps@k\ps@bothword\markdisc\else\markring\fi\else\marksquare\fi}

% ---------------------------------------------------------------- headline theorems
% \begin{headline}{label}{name}{subtitle} ... \end{headline} with \railitem calls given by
% \headlinerail{...} before the body.
\newcounter{headline}
\newcommand\headlinerail[1]{\gdef\ps@hlrail{#1}}
\newenvironment{headline}[3]{\par\addvspace{14pt}\needspace{24\baselineskip}%
  \refstepcounter{headline}\label{#1}%
  \hair\nointerlineskip\vskip4pt
  \noindent\rail{\ps@hlrail}%
  {\fontsize{10}{13}\ps@titleface\MakeUppercase{#2}}\enspace{\color{muted}#3}\par\vskip3pt
  \begingroup}{\par\endgroup\vskip4pt}

% ---------------------------------------------------------------- bibliography
% Each entry: key in the number face, hanging; then the source; then what is cited from it,
% by theorem or equation number, and where the local copy is.
\renewenvironment{thebibliography}[1]{\divisionstar{References}{Unless an entry says that we
  have not read it, each source was read in the local copy named under the entry; theorems are
  cited by their numbers there.}%
  \small\list{}{\settowidth\labelwidth{\ps@num[#1]}\leftmargin\labelwidth
    \advance\leftmargin 3mm\labelsep 3mm\itemsep 4pt\parsep 0pt
    \def\makelabel##1{\hss{\ps@num##1}}}}{\endlist}
\def\@biblabel#1{#1}
\newcommand\citedfor[1]{\par\vskip1pt{\color{muted}#1}}
% the label in the number face, a note (theorem number) in the text face
\renewcommand\@cite[2]{{\ps@num[#1}\if@tempswa, #2\fi{\ps@num]}}

% ---------------------------------------------------------------- lists
\RequirePackage{enumitem}
\setlist[description]{font=\ps@semibold,leftmargin=0pt,labelsep=0.5em,itemsep=2.5pt,parsep=0pt,topsep=3pt}
\setlist[itemize]{leftmargin=1.2em,label=\textendash,itemsep=1pt,parsep=0pt,topsep=2pt}
\setlist[enumerate]{leftmargin=1.6em,itemsep=1pt,parsep=0pt,topsep=2pt}

% ---------------------------------------------------------------- links
\RequirePackage[hidelinks,bookmarksnumbered]{hyperref}
\hypersetup{pdfcreator={proofsheet.cls (LuaLaTeX)}}
\AtBeginDocument{\setlength\ps@stepw{8.2mm}%
  \directlua{proofsheet_set(\number\ps@stepw, \number\baselineskip)}}
\endinput
