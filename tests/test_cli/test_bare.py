"""Tests for the bare CLI (executing the script without a subcommand)."""


def test_no_args_prints_help(styleguide):
    """Tests that running the styleguide without any arguments prints the help info."""
    result = styleguide()

    # With click <8.2, no_args_is_help is considered success (exit code 0). With click >=8.2, it's
    # considered a usage error (exit code 2).
    assert not result.exception or (
        isinstance(result.exception, SystemExit) and result.exception.code == 2
    )
    assert "Usage:" in result.output


def test_help_prints_help(styleguide):
    """Tests that running the styleguide with "--help" prints the help info."""
    result = styleguide("--help")

    assert not result.exception
    assert result.output.startswith("Usage:")
