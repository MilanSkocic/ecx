include make.in
# ---------------------------------------------------------------------
# CONFIGURATION
SETUP=setup.py pyproject.toml
PY_VERSIONS ?= 3.11 3.12 3.13 3.14 3.15
PY_LATEST = $(lastword $(PY_VERSIONS))
# ---------------------------------------------------------------------


# ---------------------------------------------------------------------
# TARGETS
.PHONY: all package wheels sdist auditwheel test example clean

all: package
# ---------------------------------------------------------------------


# ---------------------------------------------------------------------
# COMPILATION
package: wheels sdist

wheels: $(SETUP)
	@set -e; for v in $(PY_VERSIONS); do \
		echo "########### PYTHON $$v ##########"; \
		$(FPM_PY)$$v setup.py build_ext --inplace; \
		$(FPM_PY)$$v -m build --no-isolation --wheel; \
		echo "#################################"; \
	done

auditwheel: $(SETUP)
	$(FPM_AW)

sdist: $(SETUP)
	$(FPM_PY)$(PY_LATEST) -m build --no-isolation --sdist

test: $(SETUP)
	@set -e; for v in $(PY_VERSIONS); do \
		$(FPM_PY)$$v setup.py build_ext --inplace; \
		$(FPM_PY)$$v -m pytest -v; \
	done

example: $(SETUP)
	$(FPM_PY)$(PY_LATEST) setup.py build_ext --inplace
	$(FPM_PY)$(PY_LATEST) ../example/example.py
# ---------------------------------------------------------------------


# ---------------------------------------------------------------------
# OTHERS 
clean: 
	rm -rf build 
	rm -rf dist 
	rm -rf *.egg-info 
	rm -rf __pycache__ 
	rm -rf wheelhouse 
	rm -rf $(FPM_PY_SRC)/__pycache__
	rm -f $(FPM_PY_SRC)/$(FPM_NAME)
	rm -f $(FPM_PY_SRC)/$(FPM_NAME).exe
	rm -f $(FPM_PY_SRC)/*.a 
	rm -f $(FPM_PY_SRC)/*.so 
	rm -f $(FPM_PY_SRC)/*.dylib 
	rm -f $(FPM_PY_SRC)/*.dll 
	rm -f $(FPM_PY_SRC)/*.dll.a 
	rm -f $(FPM_PY_SRC)/*.pyd
	rm -rf $(FPM_PY_SRC)/linux
	rm -rf $(FPM_PY_SRC)/darwin
	rm -rf $(FPM_PY_SRC)/windows
# ---------------------------------------------------------------------
