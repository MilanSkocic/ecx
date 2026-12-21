# SPDX-License-Identifier: MIT
"""Python wrapper of the (Modern Fortran) ecx library."""
import platform
import subprocess
import sys
from pathlib import Path
from typing import Union
import numpy as np
import array
from . import _ecx

__version__ = _ecx.__version__


def main():
    binary = Path(__file__).parent / platform.system().lower() / "bin" / "ecx"
    if platform.system() == "Windows":
        binary = binary.with_suffix(".exe")

    res = subprocess.run([binary] + sys.argv[1:])
    sys.exit(res.returncode)

# utilities
def _cast_ndarray(X):
    """
    Cast X to numpy 1d-array.

    Parameters
    ----------
    X: int, floar, array-like
        Variable to be casted.
    Returns
    -------
    X_: 1d-array
        Numpy ndarray of rank 1.
    """
    scalar = False
    if isinstance(X, (int, float)):
        X_ = np.asarray((X,), dtype="f8")
        scalar = True
    elif isinstance(X, np.ndarray):
        if X.ndim == 1:
            X_ = np.asarray(X, dtype="f8")
        else:
            raise TypeError("X must be a 1d-array of floats.")
    elif isinstance(X, array.array):
        X_ = np.asarray(X, dtype="f8")
    elif isinstance(X, list):
        X_ = np.asarray(X, dtype="f8")
    elif isinstance(X, tuple):
        X_ = np.asarray(X, dtype="f8")
    else:
        raise TypeError("X must be a 1d-array of floats.")

    return X_, scalar



def z(e, w, p):
    """
    Compute the complex impedance of the element e.

    Parameters
    ----------
    e: str
        Electrochemical element: R, C, L, Q, O, T, G.
    w: int, float or 1d-array 
        Angular frequencies in rad.s-1.
    p: 1d-array, shape=(3,)
        Parameters defining the element e.

    Returns
    -------
    z: complex
        Complex impedance in Ohm.
    """
    _e = str(e)
    _w, w_scalar = _cast_ndarray(w)
    _p, p_scalar = _cast_ndarray(p)

    if p_scalar:
        raise TypeError("p must an array-like object with 3 elements.")
    
    res = np.asarray(_ecx.z(_e, _w, _p))

    if w_scalar:
        return float(res[0])
    else:
        return res

def q2c(Q, a, p):
    """
    Compute the effective capacitance C from the CPE parameters Q and a.
    The adequate formula is chosen according to the values passed in
    the argument p. Three methods are commonly used in electrochemistry
    for determining the effective capacitance depending on the phenomenon 
    responsible for the CPE-like behavior:
      o Surface Time-Constant Distribution: stcd
      o Normal Time-Constant Disribution: ntcd
      o Minimal value of ImZ: angular frequence
    
    The adequate method is applied according to the values of p.  
     - STCD      p[1]> 0.0, p[2]> 0.0, p[3]<=0.0
     - NSTD      p[1]> 0.0, p[2]<=0.0, p[3]<=0.0
     - PEAK      p[1]<=0.0, p[2]<=0.0, p[3]> 0.0

    Parameters
    ----------
    Q: int, float or 1d-array.
        CPE parameter in S.s^a or Ohm.s^a.
    a: int, float or 1d-array.
        CPE exponent.
    p: array, shape=(3,). 
        p = [R, Re, wmax].

    Returns
    -------
    C: int, float or 1d-array.
        Effective capacitance in F.
    """
    _Q, _Qs = _cast_ndarray(Q)
    _a, _as = _cast_ndarray(a)
    _p, _ps = _cast_ndarray(p)

    if _ps:
        raise TypeError("p must an array-like object with at least 3 elements.")
    
    if _p.size < 3:
        raise TypeError("p must have of size of at least 3 elements.")

    if _Q.size != _a.size:
        raise TypeError("Q and a must have the same size.")
    
    res = np.asarray(_ecx.q2c(_Q, _a, _p))

    if _Qs and _as:
        return float(res[0])
    else:
        return res
