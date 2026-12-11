import sprawl_evals


def test_package_imports_and_reports_version() -> None:
    assert sprawl_evals.__version__ == "0.1.0"
