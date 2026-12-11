import sprawl_core


def test_package_imports_and_reports_version() -> None:
    assert sprawl_core.__version__ == "0.1.0"
