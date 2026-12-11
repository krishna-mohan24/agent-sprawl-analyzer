import sprawl_collectors


def test_package_imports_and_reports_version() -> None:
    assert sprawl_collectors.__version__ == "0.1.0"
