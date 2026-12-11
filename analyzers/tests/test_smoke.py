import sprawl_analyzers


def test_package_imports_and_reports_version() -> None:
    assert sprawl_analyzers.__version__ == "0.1.0"
