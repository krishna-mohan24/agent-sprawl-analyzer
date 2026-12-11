import lakeshore


def test_package_imports_and_reports_version() -> None:
    assert lakeshore.__version__ == "0.1.0"
