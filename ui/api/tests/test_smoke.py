import sprawl_api


def test_package_imports_and_reports_version() -> None:
    assert sprawl_api.__version__ == "0.1.0"
