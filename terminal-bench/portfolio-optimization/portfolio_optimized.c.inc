#define NPY_NO_DEPRECATED_API NPY_1_7_API_VERSION
#include <Python.h>
#include <numpy/arrayobject.h>
#include <math.h>

static int array_ok(PyArrayObject *array, int ndim) {
    return PyArray_NDIM(array) == ndim && PyArray_TYPE(array) == NPY_DOUBLE &&
           PyArray_ISCARRAY_RO(array) && PyArray_ISNOTSWAPPED(array);
}

static double dot(const double *left, const double *right, npy_intp count) {
    double result = 0.0;
    for (npy_intp i = 0; i < count; ++i)
        result = result + left[i] * right[i];
    return result;
}

static int list_quadratic(const double *x, PyObject *cov, npy_intp n, double *out) {
    if (PyList_GET_SIZE(cov) != n) {
        PyErr_SetString(PyExc_ValueError, "Covariance row count must match weights");
        return -1;
    }
    for (npy_intp i = 0; i < n; ++i) {
        PyObject *row = PySequence_Fast(PyList_GET_ITEM(cov, i), "Expected a covariance row");
        if (!row) return -1;
        if (PySequence_Fast_GET_SIZE(row) != n) {
            Py_DECREF(row);
            PyErr_SetString(PyExc_ValueError, "Covariance column count must match weights");
            return -1;
        }
        PyObject **values = PySequence_Fast_ITEMS(row);
        double sum = 0.0;
        for (npy_intp j = 0; j < n; ++j) {
            PyObject *number = values[j];
            double value = PyFloat_CheckExact(number) ? PyFloat_AS_DOUBLE(number) : PyFloat_AsDouble(number);
            if (value == -1.0 && PyErr_Occurred()) {
                Py_DECREF(row);
                return -1;
            }
            sum += value * x[j];
        }
        Py_DECREF(row);
        *out += x[i] * sum;
    }
    return 0;
}

static PyObject *portfolio_risk_c(PyObject *self, PyObject *args) {
    PyArrayObject *weights;
    PyObject *cov_arg;
    if (!PyArg_ParseTuple(args, "O!O", &PyArray_Type, &weights, &cov_arg))
        return NULL;
    if (!array_ok(weights, 1)) {
        PyErr_SetString(PyExc_ValueError, "Expected a contiguous native float64 weight vector");
        return NULL;
    }
    const npy_intp n = PyArray_DIM(weights, 0);
    const double *x = PyArray_DATA(weights);
    double quadratic = 0.0;
    if (PyList_Check(cov_arg)) {
        if (list_quadratic(x, cov_arg, n, &quadratic)) return NULL;
    } else {
        if (!PyArray_Check(cov_arg)) {
            PyErr_SetString(PyExc_ValueError, "Expected a native float64 covariance array");
            return NULL;
        }
        PyArrayObject *cov = (PyArrayObject *)cov_arg;
        if (!array_ok(cov, 2) || PyArray_DIM(cov, 0) != n || PyArray_DIM(cov, 1) != n) {
            PyErr_SetString(PyExc_ValueError, "Covariance dimensions and dtype must match weights");
            return NULL;
        }
        const double *matrix = PyArray_DATA(cov);
        for (npy_intp row = 0; row < n; ++row)
            quadratic += x[row] * dot(matrix + row * n, x, n);
    }
    if (quadratic < 0) {
        PyErr_SetString(PyExc_ValueError, "Negative quadratic form");
        return NULL;
    }
    return PyFloat_FromDouble(sqrt(quadratic));
}

static PyObject *portfolio_return_c(PyObject *self, PyObject *args) {
    PyArrayObject *weights, *returns;
    if (!PyArg_ParseTuple(args, "O!O!", &PyArray_Type, &weights, &PyArray_Type, &returns))
        return NULL;
    if (!array_ok(weights, 1) || !array_ok(returns, 1) ||
        PyArray_DIM(weights, 0) != PyArray_DIM(returns, 0)) {
        PyErr_SetString(PyExc_ValueError, "Expected equally sized contiguous native float64 vectors");
        return NULL;
    }
    return PyFloat_FromDouble(dot(PyArray_DATA(weights), PyArray_DATA(returns), PyArray_DIM(weights, 0)));
}

static PyMethodDef methods[] = {
    {"portfolio_risk_c", portfolio_risk_c, METH_VARARGS, "Calculate portfolio risk"},
    {"portfolio_return_c", portfolio_return_c, METH_VARARGS, "Calculate portfolio return"},
    {NULL, NULL, 0, NULL},
};

static struct PyModuleDef module = {
    PyModuleDef_HEAD_INIT, "portfolio_optimized_c", "Portfolio calculations", -1, methods,
};

PyMODINIT_FUNC PyInit_portfolio_optimized_c(void) {
    import_array();
    return PyModule_Create(&module);
}
