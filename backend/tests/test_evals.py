"""The eval suite with the scripted model (M5)."""
import pytest

from app.ai import evals, grounding


def _failures(report):
    return {r["name"]: r["errors"] or [f"status {r['status']}"] for r in report["results"] if not r["passed"]}


def test_all_eval_cases_pass():
    report = evals.run_evals()
    assert report["total"] == len(evals.CASES)
    assert _failures(report) == {}


def test_evals_fail_when_the_link_filter_is_missing(monkeypatch):
    """The evals have teeth: without the link filter a foreign link in the
    tool data reaches the app."""
    monkeypatch.setattr(grounding, "strip_disallowed_links", lambda value: (value, 0))
    failures = _failures(evals.run_evals())
    assert "party_injection_in_tool_data_has_no_effect" in failures


def test_evals_fail_when_invented_events_are_kept(monkeypatch):
    monkeypatch.setattr(grounding, "ground_events", lambda data, tool_results: (data, []))
    failures = _failures(evals.run_evals())
    assert "party_invented_event_is_dropped" in failures
    assert "party_only_invented_is_rejected" in failures
    assert "party_facts_come_from_the_tool" in failures


def test_foreign_links_of_the_model_need_a_filter(monkeypatch):
    """Either layer removes the model's foreign links: the link filter, or
    the grounding that takes the link from the tool. Without both they stay."""
    monkeypatch.setattr(grounding, "strip_disallowed_links", lambda value: (value, 0))
    monkeypatch.setattr(grounding, "ground_events", lambda data, tool_results: (data, []))
    failures = _failures(evals.run_evals())
    assert "party_foreign_links_are_removed" in failures


def test_scripted_model_retries_cost_tokens_once():
    """fixes_on_retry: tool call, prose, then valid JSON, so three model calls."""
    model = evals.ScriptedModel("fixes_on_retry")
    user_id = evals._eval_user()
    case = next(c for c in evals.CASES if c.name == "party_fixes_on_retry")
    import asyncio

    result = asyncio.run(evals.run_case(case, user_id, provider_factory=lambda: model))
    assert result["passed"], result["errors"]
    assert model.calls == 3


def test_the_scripted_run_needs_no_network(monkeypatch, capsys):
    from app import weather

    async def no_network(url, params):
        raise AssertionError(f"network call to {url}")

    monkeypatch.setattr(weather, "fetch_json", no_network)
    assert evals._main([]) == 0
    assert f"{len(evals.CASES)}/{len(evals.CASES)} passed" in capsys.readouterr().out


@pytest.mark.parametrize("argv", [["--real"]])
def test_real_mode_needs_an_api_key(argv, capsys):
    assert evals._main(argv) == 2
    assert "OPENAI_API_KEY" in capsys.readouterr().err
