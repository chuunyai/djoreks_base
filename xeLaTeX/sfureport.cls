%% ---------------------------------------------------------------------------
%% sfureport.cls — отчёты СФУ по СТУ 7.5–07–2021
%% «Общие требования к построению, изложению и оформлению документов
%%  учебной деятельности» (отчёты по лабораторным / практическим работам,
%%  практикам, рефераты, контрольные, эссе, КР).
%%
%% Компилировать XeLaTeX или LuaLaTeX (НЕ pdfLaTeX).
%%
%% Опции класса:
%%   onehalf   (по умолчанию) полуторный межстрочный интервал
%%   single    одинарный межстрочный интервал
%%   newpage   каждый раздел (\section) начинать с новой страницы
%%   bysection нумерация рисунков/таблиц/формул в пределах раздела (2.1, 2.2…)
%% ---------------------------------------------------------------------------
\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{sfureport}[2026/11/27 Отчёты СФУ по СТУ 7.5-07-2021]

\newif\ifstu@single   \stu@singlefalse
\newif\ifstu@newpage  \stu@newpagefalse
\newif\ifstu@bysec    \stu@bysecfalse
\DeclareOption{single}{\stu@singletrue}
\DeclareOption{onehalf}{\stu@singlefalse}
\DeclareOption{newpage}{\stu@newpagetrue}
\DeclareOption{bysection}{\stu@bysectrue}
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{extarticle}}
\ProcessOptions\relax

% п. 7.1.1: A4, Times New Roman 14 пт
\LoadClass[14pt,a4paper]{extarticle}

\RequirePackage{iftex}
\ifXeTeX\else\ifLuaTeX\else
  \ClassError{sfureport}{Нужен XeLaTeX или LuaLaTeX}{Смените компилятор (в Overleaf: Menu -> Compiler -> XeLaTeX).}
\fi\fi

\RequirePackage{etoolbox}

%% ---------------------------------------------------------------- шрифты --
\RequirePackage[fleqn]{amsmath}
\RequirePackage{unicode-math}
\defaultfontfeatures{Ligatures=TeX}
% Надёжный режим Overleaf: Liberation Serif с кириллицей (метрический аналог TNR).
% Для оригинального Times New Roman загрузите 4 TTF-файла в папку fonts/.
\newif\ifstutimes
\IfFileExists{fonts/times.ttf}{%
  \IfFileExists{fonts/timesbd.ttf}{%
    \IfFileExists{fonts/timesi.ttf}{%
      \IfFileExists{fonts/timesbi.ttf}{\stutimestrue}{}%
    }{}%
  }{}%
}{}
\ifstutimes
  \setmainfont{times.ttf}[Path=fonts/,BoldFont=timesbd.ttf,ItalicFont=timesi.ttf,BoldItalicFont=timesbi.ttf]
  \newfontfamily\cyrillicfont{times.ttf}[Path=fonts/,Script=Cyrillic,BoldFont=timesbd.ttf,ItalicFont=timesi.ttf,BoldItalicFont=timesbi.ttf]
\else
  \setmainfont{Liberation Serif}
  \newfontfamily\cyrillicfont[Script=Cyrillic]{Liberation Serif}
  \ClassWarningNoLine{sfureport}{Times New Roman files not supplied; using Liberation Serif}
\fi
\setmonofont{Liberation Mono}
\newfontfamily\cyrillicfonttt[Script=Cyrillic]{Liberation Mono}
\IfFontExistsTF{TeX Gyre Termes Math}{\setmathfont{TeX Gyre Termes Math}}{}

%% ------------------------------------------------------------------ язык --
\RequirePackage{polyglossia}
\setmainlanguage{russian}
\setotherlanguage{english}
\gappto\captionsrussian{%
  \renewcommand{\figurename}{Рисунок}%
  \renewcommand{\tablename}{Таблица}%
  \renewcommand{\contentsname}{Содержание}%
  \renewcommand{\refname}{Список использованных источников}}

%% -------------------------------------------------- поля, интервал, абзац --
% п. 7.1.2: вертикальная ориентация — левое 30, правое 10, верхнее и нижнее 20 мм
\RequirePackage[a4paper,left=30mm,right=10mm,top=20mm,bottom=20mm,footskip=10mm]{geometry}
\RequirePackage{pdflscape}

% п. 7.1.2, 7.7.2: альбомный лист (левое и правое 20, верхнее 30, нижнее 10 мм)
\newenvironment{stulandscape}{%
  \clearpage
  \begin{landscape}%
}{%
  \end{landscape}%
}

\newlength{\stulineskip}   % «одна строка» для отбивок вокруг заголовков и формул
\ifstu@single
  \setlength{\stulineskip}{16pt}
  \renewcommand{\baselinestretch}{1}
\else
  % 17 пт (базовая строка 14 пт) * 1.42 ≈ 24 пт — как «1,5 строки» в Word
  \setlength{\stulineskip}{24pt}
  \renewcommand{\baselinestretch}{1.42}
\fi
\newcommand{\stusingle}{\renewcommand{\baselinestretch}{1}\selectfont}

\setlength{\parindent}{1.25cm}   % п. 7.1.1: абзацный отступ 12,5 мм (5 знаков)
\setlength{\parskip}{0pt}
\RequirePackage{indentfirst}
\raggedbottom
\emergencystretch=2em
\setcounter{secnumdepth}{4}      % п. 7.4.2: разделы, подразделы, пункты, подпункты
\setcounter{tocdepth}{3}

%% ------------------------------------------------------- нумерация страниц --
% п. 7.2: внизу по центру, 14 пт, без номера на титульном листе, сквозная
\RequirePackage{fancyhdr}
\fancypagestyle{stu}{%
  \fancyhf{}%
  \fancyfoot[C]{\normalfont\thepage}%
  \renewcommand{\headrulewidth}{0pt}%
  \renewcommand{\footrulewidth}{0pt}}
\fancypagestyle{plain}{%
  \fancyhf{}%
  \fancyfoot[C]{\normalfont\thepage}%
  \renewcommand{\headrulewidth}{0pt}%
  \renewcommand{\footrulewidth}{0pt}}
\pagestyle{stu}

%% ----------------------------------------------------------------- заголовки --
% п. 7.4, 7.5: арабские цифры, первая строка с абзацного отступа 12,5 мм,
% продолжение от левого поля, прописная первая буква, полужирный, без точки,
% без переносов, отбивка в одну строку до и после.
\RequirePackage{titlesec}
\newcommand{\stu@headfmt}{%
  \normalfont\bfseries\hyphenpenalty=10000\exhyphenpenalty=10000\rightskip=0pt plus 1fil\relax}
\titleformat{\section}[block]{\stu@headfmt}{\hspace*{\parindent}\thesection}{0.5em}{}
\titleformat{\subsection}[block]{\stu@headfmt}{\hspace*{\parindent}\thesubsection}{0.5em}{}
\titleformat{\subsubsection}[block]{\stu@headfmt}{\hspace*{\parindent}\thesubsubsection}{0.5em}{}
\titleformat{\paragraph}[block]{\stu@headfmt}{\hspace*{\parindent}\theparagraph}{0.5em}{}
\titlespacing{\section}{0pt}{\stulineskip}{\stulineskip}
\titlespacing{\subsection}{0pt}{\stulineskip}{\stulineskip}
\titlespacing{\subsubsection}{0pt}{\stulineskip}{\stulineskip}
\titlespacing{\paragraph}{0pt}{\stulineskip}{\stulineskip}

\ifstu@newpage
  \let\stu@oldsection\section
  \renewcommand{\section}{\clearpage\stu@oldsection}
\fi

% п. 6.1: структурные элементы — по центру, ПРОПИСНЫМИ, полужирным, без номера,
% с новой страницы. В содержании — «Введение», «Заключение» и т.д.
\newcommand{\structsection}[1]{%
  \clearpage
  \phantomsection
  \addcontentsline{toc}{section}{#1}%
  {\centering\normalfont\bfseries\MakeUppercase{#1}\par}%
  \nopagebreak\vspace{\stulineskip}\nopagebreak}

%% ---------------------------------------------------------------- содержание --
% п. 6.4, прил. Т: разделы с начала строки, подразделы +2 знака, пункты +2 знака, отточие
\RequirePackage{tocloft}
\renewcommand{\cftdotsep}{2.5}
\renewcommand{\cftsecleader}{\cftdotfill{\cftdotsep}}
\renewcommand{\cftsubsecleader}{\cftdotfill{\cftdotsep}}
\renewcommand{\cftsubsubsecleader}{\cftdotfill{\cftdotsep}}
\renewcommand{\cftsecfont}{\normalfont}
\renewcommand{\cftsecpagefont}{\normalfont}
\setlength{\cftbeforesecskip}{0pt}
\setlength{\cftbeforesubsecskip}{0pt}
\setlength{\cftbeforesubsubsecskip}{0pt}
\setlength{\cftsecindent}{0pt}
\setlength{\cftsecnumwidth}{1.2em}
\setlength{\cftsubsecindent}{1em}
\setlength{\cftsubsecnumwidth}{2.4em}
\setlength{\cftsubsubsecindent}{2em}
\setlength{\cftsubsubsecnumwidth}{3.4em}

\newcommand{\stutoc}{%
  \clearpage
  {\centering\normalfont\bfseries\MakeUppercase{Содержание}\par}%
  \vspace{\stulineskip}%
  {\stusingle\@starttoc{toc}}}

%% --------------------------------------------------- список сокращений (6.8) --
% п. 6.8: перечень столбцом, слева сокращения (в алфавитном порядке), справа расшифровка
\newenvironment{stuabbrev}{%
  \structsection{Список сокращений}%
  \noindent\begin{tabularx}{\textwidth}{@{}l@{\hspace{1em}--\hspace{1em}}Z@{}}%
}{%
  \end{tabularx}\par
}

%% ---------------------------------------------------------- приложения (7.11) --
\newcounter{stuappendix}
% п. 7.11.2: прописные буквы без Ё, З, Й, О, Ч, Ь, Ы, Ъ
\newcommand{\stuappletter}[1]{\ifcase#1\or А\or Б\or В\or Г\or Д\or Е\or Ж\or И\or К\or Л\or М\or Н\or П\or Р\or С\or Т\or У\or Ф\or Х\or Ц\or Ш\or Щ\or Э\or Ю\or Я\else ?\fi}
\newcommand{\stuappendix}[2][]{%
  \clearpage
  \refstepcounter{stuappendix}%
  \setcounter{figure}{0}\setcounter{table}{0}\setcounter{equation}{0}\setcounter{section}{0}%
  \renewcommand{\thefigure}{\stuappletter{\value{stuappendix}}.\arabic{figure}}%
  \renewcommand{\thetable}{\stuappletter{\value{stuappendix}}.\arabic{table}}%
  \renewcommand{\theequation}{\stuappletter{\value{stuappendix}}.\arabic{equation}}%
  \renewcommand{\thesection}{\stuappletter{\value{stuappendix}}.\arabic{section}}%
  \phantomsection
  \addcontentsline{toc}{section}{Приложение \stuappletter{\value{stuappendix}}\ #2}%
  {\centering\normalfont\bfseries ПРИЛОЖЕНИЕ \stuappletter{\value{stuappendix}}\par
   \if\relax\detokenize{#1}\relax\else{\normalfont\mdseries(#1)}\par\fi
   #2\par}%
  \nopagebreak\vspace{\stulineskip}\nopagebreak}

% п. 7.11.5: продолжение и окончание многостраничного приложения-таблицы
\newcommand{\stuappendixcont}{%
  \clearpage
  \noindent Продолжение приложения \stuappletter{\value{stuappendix}}\par
  \nopagebreak\vspace{\stulineskip}\nopagebreak}
\newcommand{\stuappendixend}{%
  \clearpage
  \noindent Окончание приложения \stuappletter{\value{stuappendix}}\par
  \nopagebreak\vspace{\stulineskip}\nopagebreak}

%% ------------------------------------------------ перечисления (п. 7.4.3) --
\RequirePackage{enumitem}
% строчные буквы без ё, з, й, о, ч, ь, ы, ъ
\newcommand{\@stuasbuk}[1]{\ifcase#1\or а\or б\or в\or г\or д\or е\or ж\or и\or к\or л\or м\or н\or п\or р\or с\or т\or у\or ф\or х\or ц\or ш\or щ\or э\or ю\or я\else ?\fi}
\newcommand{\stuasbuk}[1]{\@stuasbuk{\csname c@#1\endcsname}}
\AddEnumerateCounter{\stuasbuk}{\@stuasbuk}{ю}
\setlist{itemsep=0pt,parsep=0pt,topsep=0pt,partopsep=0pt,leftmargin=0pt,labelindent=0pt,align=left}
\setlist[itemize,1]{label={-},labelwidth=0.6em,labelsep=0.4em,itemindent=\dimexpr1.25cm+1em\relax}
\setlist[enumerate,1]{label=\stuasbuk*),labelwidth=1em,labelsep=0.4em,itemindent=\dimexpr1.25cm+1.4em\relax}
\setlist[enumerate,2]{label=\arabic*),labelwidth=1em,labelsep=0.4em,itemindent=\dimexpr1.25cm+2.4em\relax}
\setlist[itemize,2]{label={-},labelwidth=0.6em,labelsep=0.4em,itemindent=\dimexpr1.25cm+2em\relax}

%% -------------------------------------------- формулы, рисунки, таблицы --
\setlength{\mathindent}{1.25cm}   % п. 7.6.1: формулы с абзацного отступа
\setlength{\abovedisplayskip}{\stulineskip}
\setlength{\belowdisplayskip}{\stulineskip}
\setlength{\abovedisplayshortskip}{\stulineskip}
\setlength{\belowdisplayshortskip}{\stulineskip}

% п. 7.6.5: пояснение символов — «где» без двоеточия и абзацного отступа
\newlength{\stu@gdewidth}
\newenvironment{gde}{%
  \settowidth{\stu@gdewidth}{где\ }%
  \list{}{\setlength\leftmargin{\stu@gdewidth}\setlength\itemindent{0pt}%
    \setlength\labelwidth{0pt}\setlength\labelsep{0pt}\setlength\parsep{0pt}%
    \setlength\itemsep{0pt}\setlength\topsep{0pt}\setlength\partopsep{0pt}%
    \setlength\listparindent{0pt}}%
  \item[]\hspace*{-\stu@gdewidth}где\ \ignorespaces}%
 {\endlist}
\newcommand{\gdeitem}{\item[]}

\RequirePackage{graphicx}
\RequirePackage{float}
\floatplacement{figure}{H}
\floatplacement{table}{H}
\setlength{\intextsep}{\stulineskip}
\setlength{\floatsep}{\stulineskip}
\setlength{\textfloatsep}{\stulineskip}

\RequirePackage{caption}
\DeclareCaptionLabelSeparator{stu}{\space\textendash\space}
\captionsetup{font=normalsize,labelfont=normalfont,textfont=normalfont,labelsep=stu,indent=0pt}
% п. 7.8.3: рисунок — подпись снизу по центру, 14 пт
\captionsetup[figure]{position=bottom,justification=centering,singlelinecheck=false,skip=6pt}
% п. 7.7.3: таблица — подпись сверху слева без абзацного отступа, 14 пт
\captionsetup[table]{position=top,justification=raggedright,singlelinecheck=false,skip=3pt}

% п. 7.8.3: поясняющие данные к иллюстрации (12 пт, под рисунком, выше подписи)
\newcommand{\figlegend}[1]{%
  \par\vspace{4pt}{\small\stusingle #1\par}}

% п. 7.8.4: подпись для последующих листов многостраничного рисунка
\newcommand{\figcontcaption}[1]{%
  \par\vspace{6pt}{\centering\normalfont\figurename\ \thefigure, лист #1\par}}

\RequirePackage{array,longtable,multirow,tabularx}
\newcolumntype{C}[1]{>{\centering\arraybackslash}p{#1}}
\newcolumntype{L}[1]{>{\raggedright\arraybackslash}p{#1}}
\newcolumntype{Y}{>{\centering\arraybackslash}X}
\newcolumntype{Z}{>{\raggedright\arraybackslash}X}
\renewcommand{\arraystretch}{1.15}

% п. 7.7.13: в таблицах шрифт 10–12 пт (\small ≈ 12 пт), одинарный интервал
\AtBeginEnvironment{table}{\par\small\stusingle}
\AtBeginEnvironment{longtable}{\small\stusingle}
\g@addto@macro\@floatboxreset{\centering}

% п. 7.7.8: единица измерения справа над таблицей, 12 пт
\newcommand{\tableunit}[1]{\par\nopagebreak\hfill{\small #1}\par\nopagebreak}

% п. 7.7.4, 7.7.7: заголовки граф — полужирный по центру, двойная линия под головкой.
% Опциональный аргумент задаёт ширину колонки для переноса длинных заголовков:
%   \stuhead{Текст}            или  \stuhead[3.5cm]{Длинный заголовок графы}
%   \stuheadfirst{Текст}       или  \stuheadfirst[4cm]{Длинный заголовок боковика}
\newcommand{\stuhead}[2][]{%
  \if\relax\detokenize{#1}\relax
    \multicolumn{1}{c|}{\textbf{#2}}%
  \else
    \multicolumn{1}{C{#1}|}{\textbf{#2}}%
  \fi}
\newcommand{\stuheadfirst}[2][]{%
  \if\relax\detokenize{#1}\relax
    \multicolumn{1}{|c|}{\textbf{#2}}%
  \else
    \multicolumn{1}{|C{#1}|}{\textbf{#2}}%
  \fi}
% Объединённый заголовок на несколько граф (многоуровневая головка, рис. 1 СТУ)
\newcommand{\stuspanhead}[2]{\multicolumn{#1}{c|}{\textbf{#2}}}
\newcommand{\stuspanheadfirst}[2]{\multicolumn{#1}{|c|}{\textbf{#2}}}
\newcommand{\stuheadend}{\hline\hline}

% п. 7.7.11: сноска к таблице — в конце таблицы над нижней линией
% Использование: \tablefoot{число_колонок}{ширина_таблицы}{* Пояснение...}
\newcommand{\tablefoot}[3]{%
  \multicolumn{#1}{|L{#2}|}{\footnotesize #3} \\ \hline}

% п. 7.7.9: подписи для многостраничных таблиц (longtable)
% Ставить в \endhead и (при необходимости) в начале последней части:
\newcommand{\stultcont}[1]{%
  \multicolumn{#1}{@{}l@{}}{\normalfont Продолжение таблицы~\thetable} \\[3pt]}
\newcommand{\stultend}[1]{%
  \multicolumn{#1}{@{}l@{}}{\normalfont Окончание таблицы~\thetable} \\[3pt]}

%% ------------------------------------------------------------ листинги кода --
\RequirePackage{listings}
\lstset{basicstyle=\ttfamily\small,breaklines=true,columns=fullflexible,keepspaces=true,
  tabsize=4,showstringspaces=false,captionpos=t,frame=single,numbers=left,
  numberstyle=\tiny,xleftmargin=1.5em,framexleftmargin=1.5em,aboveskip=\stulineskip,belowskip=\stulineskip}
\renewcommand{\lstlistingname}{Листинг}
\captionsetup[lstlisting]{position=top,justification=raggedright,singlelinecheck=false,skip=3pt}

%% ------------------------------------------------ список источников (7.10) --
% п. 7.10.2: нумерация арабскими цифрами с точкой, с абзацного отступа, сквозная
\renewcommand\@biblabel[1]{#1.}
\renewenvironment{thebibliography}[1]
  {\structsection{Список использованных источников}%
   \list{\@biblabel{\@arabic\c@enumiv}}%
        {\settowidth\labelwidth{\@biblabel{#1}}%
         \setlength\leftmargin{0pt}\setlength\labelsep{0.5em}%
         \setlength\itemindent{\dimexpr\parindent+\labelwidth+\labelsep\relax}%
         \setlength\itemsep{0pt}\setlength\parsep{0pt}\setlength\topsep{0pt}%
         \setlength\partopsep{0pt}\setlength\listparindent{0pt}%
         \usecounter{enumiv}\let\p@enumiv\@empty
         \renewcommand\theenumiv{\@arabic\c@enumiv}}%
   \sloppy\clubpenalty4000\@clubpenalty\clubpenalty\widowpenalty4000\sfcode`\.\@m}
  {\def\@noitemerr{\@latex@warning{Empty `thebibliography' environment}}\endlist}

%% ----------------------------------------------- нумерация в пределах раздела --
\ifstu@bysec
  \RequirePackage{chngcntr}
  \counterwithin{figure}{section}
  \counterwithin{table}{section}
  \counterwithin{equation}{section}
\fi

%% -------------------------------------------------------------- титульный лист --
% Форма — приложения М / Н СТУ 7.5–07–2021 (отчёт по лабораторной/практической
% работе, реферат, контрольная, эссе и т.п.)
\def\stu@institute{Название института}
\def\stu@department{Название кафедры}
\def\stu@worktype{Отчёт по лабораторной работе}
\def\stu@discipline{}
\def\stu@teacher{Фамилия И. О.}
\def\stu@group{Номер группы, номер зачётной книжки}
\def\stu@city{Красноярск}
\newcommand{\institute}[1]{\def\stu@institute{#1}}
\newcommand{\department}[1]{\def\stu@department{#1}}
\newcommand{\worktype}[1]{\def\stu@worktype{#1}}
\newcommand{\discipline}[1]{\def\stu@discipline{#1}}
\newcommand{\teacher}[1]{\def\stu@teacher{#1}}
\newcommand{\studentgroup}[1]{\def\stu@group{#1}}
\newcommand{\city}[1]{\def\stu@city{#1}}
\date{\number\year}

\newcommand{\stufield}[2][]{\par\noindent{\centering #2\par}}

\renewcommand{\maketitle}{%
  \begin{titlepage}%
    \thispagestyle{empty}%
    \stusingle
    \centering
    {\normalsize Министерство науки и высшего образования РФ\par}
    {\fontsize{12}{14.5}\selectfont
     Федеральное государственное автономное\par
     образовательное учреждение высшего образования\par
     \textbf{«СИБИРСКИЙ ФЕДЕРАЛЬНЫЙ УНИВЕРСИТЕТ»}\par}
    \vspace{1.5\baselineskip}
    {\centering \stu@institute\par}
    \vspace{0.5\baselineskip}
    {\centering \stu@department\par}
    \vfill
    {\fontsize{16}{19}\selectfont\MakeUppercase{\stu@worktype}\par}
    \ifx\stu@discipline\@empty\else
      \vspace{0.7\baselineskip}
      {\centering по \stu@discipline\par}
    \fi
    \vspace{0.7\baselineskip}
    {\centering \@title\par}
    \vfill
    \renewcommand{\arraystretch}{1.4}%
    \noindent\begin{tabular*}{\textwidth}{@{}l@{\extracolsep{\fill}}c@{\hspace{1em}}c@{\hspace{1em}}r@{}}
      Преподаватель & & \makebox[3.2cm]{\hrulefill} & \stu@teacher \\[1.5ex]
      Студент & \stu@group & \makebox[3.2cm]{\hrulefill} & \@author
    \end{tabular*}\par
    \vfill
    \stu@city\ \@date\par
  \end{titlepage}%
  \setcounter{page}{2}}  % п. 7.2.2: титульный лист входит в нумерацию без номера

%% ------------------------------------------------------------------ гиперссылки --
\RequirePackage[unicode,hidelinks]{hyperref}
\AtBeginDocument{\hypersetup{pdftitle={\@title},pdfauthor={\@author}}}

% Оформление команд/путей в тексте основным шрифтом (для строгого нормоконтроля)
\renewcommand{\texttt}[1]{\textrm{#1}}
\renewcommand{\verbatim@font}{\normalfont\rmfamily}
\AtBeginDocument{%
  \urlstyle{rm}%
  \DeclareUrlCommand\path{\urlstyle{rm}}%
}

\clubpenalty=10000
\widowpenalty=10000
\brokenpenalty=10000
\endinput
