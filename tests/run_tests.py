#!/usr/bin/env python3
import subprocess, re, math, sys
from itertools import product

# Atomic masses must match atom_table.cpp
atomic = {
    'H': 1.008, 'HE': 4.0026, 'LI': 6.94, 'BE': 9.0122,
    'B': 10.81, 'C': 12.011, 'N': 14.007, 'O': 15.999,
    'F': 18.998, 'NE': 20.180, 'NA': 22.990, 'MG': 24.305,
    'AL': 26.982, 'SI': 28.085, 'P': 30.974, 'S': 32.06,
    'CL': 35.45, 'AR': 39.948, 'K': 39.098, 'CA': 40.078
}

# Parser for formulas to compute expected weight
class FormulaError(Exception): pass

def parse_formula(s, i=0):
    total = 0.0
    n = len(s)
    while i < n:
        c = s[i]
        if c == '(':
            sub, i = parse_formula(s, i+1)
            # read number if any
            num = 0
            while i < n and s[i].isdigit():
                num = num*10 + int(s[i]); i += 1
            if num == 0: num = 1
            total += sub * num
        elif c == ')':
            return total, i+1
        elif c.isalpha():
            # element handling: try two-letter symbol first (as lexer does), else single letter
            # normalize letters to upper-case
            ch1 = s[i].upper()
            ch2 = s[i+1].upper() if i+1 < n and s[i+1].isalpha() else ''
            el = None
            if ch2:
                cand = (ch1 + ch2).upper()
                if cand in atomic:
                    el = cand
                    i += 2
            if el is None:
                el = ch1
                i += 1
            if el not in atomic:
                raise FormulaError(f"Unknown element: {el}")
            # read number
            num = 0
            while i < n and s[i].isdigit():
                num = num*10 + int(s[i]); i += 1
            if num == 0: num = 1
            total += atomic[el] * num
        elif c.isdigit():
            # malformed: number without element/group
            raise FormulaError(f"Unexpected number at pos {i}")
        elif c in ' \t\r\n':
            i += 1
            continue
        else:
            raise FormulaError(f"Unexpected character '{c}' at pos {i}")
    return total, i

# Generate formulas: a mixture of common molecules and programmatic combinations
base_formulas = [
    'H2', 'O2', 'N2', 'Cl2', 'F2', 'CO2', 'CH4', 'NH3', 'H2O', 'H2O2', 'O3',
    'C2H6', 'C3H8', 'C4H10', 'C6H6', 'C2H5OH', 'CH3OH', 'NaCl', 'KCl', 'CaCl2', 'MgO',
    'SO2', 'SO3', 'H2S', 'PH3', 'P4', 'SiO2', 'NO2', 'NO', 'N2O', 'HCl', 'HF'
]

# Add sugars and small organics
base_formulas += ['C6H12O6', 'C12H22O11', 'CH3CH2OH', 'C2H4', 'C2H2']

# Add grouped patterns
base_formulas += ['(CH3)2OH', 'CH3(CH2)4CH3', '(C2H5)2O']

# Programmatic simple combinations of C, H, O, N up to small sizes
els = ['C','H','O','N','S','P','CL','NA','MG','CA']
for c_cnt in range(1,7):
    for h_cnt in [1,2,4,6,8,12]:
        f = f"C{c_cnt}H{h_cnt}"
        base_formulas.append(f)

# salts and oxides combos
salts = ['NA','K','CA','MG']
anions = ['CL','O','S']
for a in salts:
    for b in anions:
        base_formulas.append(a+b)
        base_formulas.append(a+b+'2')

# ensure uniqueness and limit to >=100
formulas = []
for f in base_formulas:
    s = f.replace(' ', '').replace('\n','')
    # canonicalize element case: each letter-run -> First upper, rest lower
    def canonicalize(s):
        out = ''
        i = 0
        n = len(s)
        while i < n:
            if s[i].isalpha():
                j = i
                while j < n and s[j].isalpha(): j += 1
                run = s[i:j]
                run = run[0].upper() + run[1:].lower() if len(run) > 0 else run
                out += run
                i = j
            else:
                out += s[i]
                i += 1
        return out
    s = canonicalize(s)
    if s not in formulas:
        formulas.append(s)

# pad with systematic generation of simple formulas until >=120
i = 1
while len(formulas) < 120:
    formulas.append(f"C{i}H{2*i+2}")
    i += 1

# function to run chem_parser for one formula and extract molecular weight
mw_regex = re.compile(r"Molecular Weight:\s*([0-9]+\.?[0-9]*)")

def run_parser(formula):
    # interact with program: choose 1, send formula, then choose 2 to exit
    p = subprocess.Popen(['./chem_parser'], stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    inp = f"1\n{formula}\n2\n"
    out, _ = p.communicate(inp, timeout=5)
    return out

failures = []
with open('tests/results.log','w') as log:
    for f in formulas:
        try:
            expected, _ = parse_formula(f)
        except FormulaError as e:
            expected = None
        out = run_parser(f)
        # write output to log
        log.write(f"--- FORMULA: {f} ---\n")
        log.write(out + "\n")
        m = mw_regex.search(out)
        if m:
            actual = float(m.group(1))
            if expected is None:
                failures.append((f, 'expected_error', actual, out))
            else:
                if not math.isclose(actual, expected, rel_tol=1e-3, abs_tol=0.05):
                    failures.append((f, expected, actual, out))
        else:
            # no molecular weight printed -> failure
            failures.append((f, expected, None, out))

# write failures
with open('tests/failures.log','w') as flog:
    for item in failures:
        flog.write(str(item) + '\n\n')

print(f"Total formulas tested: {len(formulas)}")
print(f"Failures: {len(failures)}")
if len(failures) > 0:
    print('Sample failure entries written to tests/failures.log')
    sys.exit(2)
else:
    print('All tests passed within tolerance')
    sys.exit(0)
