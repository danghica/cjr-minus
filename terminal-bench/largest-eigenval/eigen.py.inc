import numpy as np
from scipy.linalg.lapack import dgeev

def find_dominant_eigenvalue_and_eigenvector(matrix):
    real, imag, _, right, status = dgeev(matrix, compute_vl=0, compute_vr=1)
    if status != 0:
        raise np.linalg.LinAlgError(f"dgeev failed with status {status}")
    index = int(np.hypot(real, imag).argmax())
    imaginary = imag[index]
    if imaginary > 0:
        return complex(real[index], imaginary), right[:, index] + 1j * right[:, index + 1]
    if imaginary < 0:
        return complex(real[index], imaginary), right[:, index - 1] - 1j * right[:, index]
    return real[index], right[:, index]
