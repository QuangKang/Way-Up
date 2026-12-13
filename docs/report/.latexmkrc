# Automatically compile report.tex to PDF using pdflatex + bibtex
$pdf_mode = 1;
$pdflatex = 'pdflatex -interaction=nonstopmode -file-line-error -synctex=1 %O %S';
$bibtex_use = 2;
@default_files = ('report.tex');
$clean_ext = 'aux bbl blg fdb_latexmk fls lof lot out synctex.gz toc';
