# The paper

The complete written proofs as a book beside the edition (`site/print/`): `paper.tex` reads every node of the final route from `../nodes/` unchanged through the class `proofsheet.cls` (trim, fonts and inks of the edition; `route.tex` gives each lemma's status from `dag.md` and `lean/`).
Build with `./build.sh` (LuaLaTeX via latexmk; writes `build-info.tex` with the commit); output `paper.pdf`.
