# Extract the eight PCPTRC 2.0 coefficient sets from the authors' R function
# (ClevelandClinicQHS/riskcalc-website, commit
# eab09c0b9730a72ed34d9de708864a39768ce336) and write R/coefficients.R.
#
# Both files are read as text only; neither is sourced or run.
#   PCPTRC/riskcalc_20180105.r  the file the web calculator loads (global.R)
#   PCPTRC/riskcalc.R           the file linked as the model source
# The script checks that the two hold identical core coefficient sets.
#
# Usage: python3 -I extract_coefficients.py riskcalc_20180105.r riskcalc.R ../R/coefficients.R
import hashlib
import re
import sys

PATTERN = re.compile(
    r"if\(a==([01]) & b==([01]) & c==([01])\)\{\s*#([^\n]*)\n"
    r"\s*no\.low=c\(([^)]*)\)\s*no\.high=c\(([^)]*)\)")


def blocks(path):
    raw = open(path, "rb").read()
    src = raw.decode("latin-1")
    found = PATTERN.findall(src)
    assert len(found) == 8, (path, len(found))
    out = {}
    for a, b, c, terms, lo, hi in found:
        key = "a%sb%sc%s" % (a, b, c)
        lo = [x.strip() for x in lo.split(",")]
        hi = [x.strip() for x in hi.split(",")]
        n = 4 + int(a) + int(b) + int(c)
        assert len(lo) == n and len(hi) == n, (key, len(lo), len(hi), n)
        for v in lo + hi:
            float(v)
        out[key] = (terms.strip(), lo, hi)
    # Order of optional terms as the function builds them.
    i_pb = src.index("if(a==1){data=c(data, priorbiopsy)}")
    i_dre = src.index("if(b==1){data=c(data, dre)}")
    i_fh = src.index("if(c==1){data=c(data, famhistory)}")
    assert i_pb < i_dre < i_fh
    assert "data=c(1, log(psa,2), age, race)" in src
    return out, hashlib.sha256(raw).hexdigest()


web, web_sha = blocks(sys.argv[1])
alt, alt_sha = blocks(sys.argv[2])
assert list(web) == list(alt)
for k in web:
    assert web[k][1:] == alt[k][1:], k

lines = [
    "# PCPTRC 2.0 multinomial logistic coefficients, transcribed by",
    "# data-raw/extract_coefficients.py from the authors' R function `risk()`",
    "# (ClevelandClinicQHS/riskcalc-website, commit",
    "# eab09c0b9730a72ed34d9de708864a39768ce336). PolyForm Noncommercial 1.0.0.",
    "# PCPTRC/riskcalc_20180105.r, the file the web calculator loads, SHA-256",
    "# %s;" % web_sha,
    "# PCPTRC/riskcalc.R holds the same eight sets, SHA-256",
    "# %s." % alt_sha,
    "#",
    "# Each model was fitted for one pattern of known optional inputs (a = prior",
    "# negative biopsy, b = DRE, c = family history known). Terms, in order:",
    "# intercept, log2(PSA), age, African American race, then the known optional",
    "# inputs in the order prior biopsy, DRE, family history.",
    ".pc_models <- list(",
]
items = []
for k, (terms, lo, hi) in web.items():
    items.append("  # %s\n  %s = list(\n    no_low = c(%s),\n    no_high = c(%s))"
                 % (terms, k, ", ".join(lo), ", ".join(hi)))
lines.append(",\n".join(items))
lines.append(")")
open(sys.argv[3], "w").write("\n".join(lines) + "\n")
print("models:", list(web))
print("sha256", sys.argv[1], web_sha)
print("sha256", sys.argv[2], alt_sha)
