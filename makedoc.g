##  this creates the documentation, needs: GAPDoc and AutoDoc packages, pdflatex
##
##  Call this with GAP from within the package directory.
##
if fail = LoadPackage("AutoDoc", ">= 2019.04.10") then
    Error("AutoDoc 2019.04.10 or newer is required");
fi;

AutoDoc(rec(
    scaffold := rec(
        TitlePage := false,
        includes := [
            "intro.xml",
            "sl2z.xml",
            "psl2z.xml",
        ],
        bib := "manual",
    ),
    autodoc := false,
    extract_examples := true,
));
QUIT;
