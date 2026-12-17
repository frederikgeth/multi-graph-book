#!/usr/bin/env python3
"""Validate and pin the scientific/executable knowledge pair across both repositories."""

from __future__ import annotations

import argparse
from collections import Counter
import hashlib
import json
import re
import sys
from pathlib import Path

from integration_profile import PROFILE, load_profile, validate_checkout

ROOT = Path(__file__).resolve().parents[1]
SCIENTIFIC = ROOT / "generated/scientific_knowledge.jsonl"
SCIENTIFIC_MANIFEST = ROOT / "generated/scientific-knowledge-manifest.json"
PAIR_MANIFEST = ROOT / "generated/federated-knowledge-pair-manifest.json"
SHA256 = re.compile(r"^[0-9a-f]{64}$")
SCHEMA_VERSION = "0.2.0"
BMOPF_EXPORT_SCHEMA_VERSION = "0.7.0"
BMOPF_FINDING_REGISTRY_SCHEMA_VERSION = "0.2.0"


def canonical_json(value: object) -> str:
    return json.dumps(value, sort_keys=True, ensure_ascii=False, separators=(",", ":"))


def sha256_bytes(value: bytes) -> str:
    return hashlib.sha256(value).hexdigest()


def sha256_file(path: Path) -> str:
    return sha256_bytes(path.read_bytes())


def records(path: Path) -> list[dict]:
    return [json.loads(line) for line in path.read_text().splitlines() if line.strip()]


def book_identity() -> dict:
    manifest = json.loads(SCIENTIFIC_MANIFEST.read_text())
    return {
        "repository": "frederikgeth/multi-graph-book",
        "schema_version": manifest["schema_version"],
        "manifest_sha256": sha256_file(SCIENTIFIC_MANIFEST),
        "corpus_sha256": manifest["corpus_sha256"],
        "knowledge_ids": manifest["knowledge_ids"],
        "release": manifest["release"],
    }


def record_seal(record: dict) -> str:
    """Digest of a BMOPFTools export record over every field except source.sha256.

    Since export schema 0.7.0 each record's source.sha256 seals the record's own
    content instead of hashing shared source files.
    """
    unsealed = json.loads(json.dumps(record))
    unsealed["source"].pop("sha256", None)
    return sha256_bytes(canonical_json(unsealed).encode())


def check_executable_records(executable: list[dict], manifest: dict) -> None:
    """Check per-record seals and the manifest's ID lists against the corpus itself.

    Schema 0.7.0 dropped the manifest's whole-corpus hash and record counts, so
    the pair binds the corpus file by its own hash and derives counts from it.
    """
    record_ids = [item["record_id"] for item in executable]
    if len(set(record_ids)) != len(record_ids):
        raise ValueError("BMOPFTools executable record IDs are not unique")
    for item in executable:
        observed = item.get("source", {}).get("sha256", "")
        if not SHA256.fullmatch(observed) or observed != record_seal(item):
            raise ValueError(f"{item['record_id']}: BMOPFTools record seal differs from its content")
    contract_ids = sorted(
        item["contract_id"] for item in executable if item["record_type"] == "executable_contract"
    )
    if contract_ids != sorted(manifest["contract_ids"]):
        raise ValueError("BMOPFTools manifest contract IDs differ from its executable corpus")
    knowledge_ids = sorted({
        knowledge_id
        for item in executable if item["record_type"] == "executable_contract"
        for knowledge_id in item["knowledge_ids"]
    })
    if knowledge_ids != sorted(manifest["knowledge_ids"]):
        raise ValueError("BMOPFTools manifest knowledge IDs differ from its executable contracts")


def bmopf_identity(root: Path) -> tuple[dict, dict[str, dict]]:
    profile = load_profile()
    validate_checkout(root, profile)
    manifest_path = root / "generated/executable-knowledge-manifest.json"
    corpus_path = root / "generated/executable_knowledge.jsonl"
    manifest = json.loads(manifest_path.read_text())
    finding_path = root / "generated/finding-registry.json"
    findings = json.loads(finding_path.read_text())
    if manifest.get("schema_version") != BMOPF_EXPORT_SCHEMA_VERSION:
        raise ValueError(
            f"BMOPFTools executable export schema {manifest.get('schema_version')} is not "
            f"the supported {BMOPF_EXPORT_SCHEMA_VERSION}"
        )
    if findings.get("schema_version") != BMOPF_FINDING_REGISTRY_SCHEMA_VERSION:
        raise ValueError(
            f"BMOPFTools Finding registry schema {findings.get('schema_version')} is not "
            f"the supported {BMOPF_FINDING_REGISTRY_SCHEMA_VERSION}"
        )
    finding_codes = [item["code"] for item in findings["findings"]]
    if len(set(finding_codes)) != len(finding_codes):
        raise ValueError("BMOPFTools Finding registry codes are not unique")
    executable = records(corpus_path)
    check_executable_records(executable, manifest)
    by_id = {item["record_id"]: item for item in executable}
    recipes_by_contract: dict[str, list[dict]] = {}
    property_suites_by_contract: dict[str, list[dict]] = {}
    operation_recipes: list[dict] = []
    for item in executable:
        if item.get("record_type") == "property_suite":
            property_suites_by_contract.setdefault(item["contract_id"], []).append(item)
            continue
        if item.get("record_type") != "recipe":
            continue
        contract_id = item.get("contract_id")
        if contract_id is None:
            operation_recipes.append({
                "recipe_id": item["recipe_id"],
                "operation": item["operation"],
                "command": item["command"],
                "expected_status": item["expected_status"],
                "expected_finding_codes": item["expected_finding_codes"],
                "knowledge_ids": item["knowledge_ids"],
                "source_sha256": item["source"]["sha256"],
            })
        else:
            recipes_by_contract.setdefault(contract_id, []).append(item)
    links: dict[str, dict] = {}
    for scientific in records(SCIENTIFIC):
        knowledge_id = scientific["knowledge_id"]
        declared = scientific["executable"]
        contract_links = []
        if declared["implementation_status"] == "not_applicable":
            links[knowledge_id] = {
                "repository": None,
                "implementation_status": "not_applicable",
                "contracts": [],
            }
            continue
        for contract_id in declared["contract_ids"]:
            record = by_id.get(f"contract:{contract_id}")
            if record is None:
                raise ValueError(f"{knowledge_id}: BMOPFTools export lacks contract {contract_id}")
            if knowledge_id not in record["knowledge_ids"]:
                raise ValueError(f"{knowledge_id}: BMOPFTools contract omits the PSK backlink")
            contract_links.append(
                {
                    "contract_id": contract_id,
                    "entrypoint": record["entrypoint"],
                    "finding_codes": record["finding_codes"],
                    "fixture_ids": record["fixture_ids"],
                    "source_sha256": record["source"]["sha256"],
                    "property_suites": [
                        {
                            "property_suite_id": suite["property_suite_id"],
                            "seed_algorithm": suite["seed_algorithm"],
                            "seed": suite["seed"],
                            "case_count": suite["case_count"],
                            "generator_domain": suite["generator_domain"],
                            "properties_checked": suite["properties_checked"],
                            "failure_classification": suite["failure_classification"],
                            "expected_finding_codes": suite["expected_finding_codes"],
                            "minimization_strategy": suite["minimization_strategy"],
                            "does_not_establish": suite["does_not_establish"],
                            "source_sha256": suite["source"]["sha256"],
                        }
                        for suite in sorted(
                            property_suites_by_contract.get(contract_id, []),
                            key=lambda value: value["property_suite_id"],
                        )
                        if knowledge_id in suite["knowledge_ids"]
                    ],
                    "recipes": [
                        {
                            "recipe_id": recipe["recipe_id"],
                            "operation": recipe["operation"],
                            "command": recipe["command"],
                            "expected_status": recipe["expected_status"],
                            "expected_finding_codes": recipe["expected_finding_codes"],
                            "source_sha256": recipe["source"]["sha256"],
                        }
                        for recipe in sorted(
                            recipes_by_contract.get(contract_id, []),
                            key=lambda value: value["recipe_id"],
                        )
                        if knowledge_id in recipe["knowledge_ids"]
                    ],
                }
            )
        links[knowledge_id] = {
            "repository": declared["repository"],
            "implementation_status": declared["implementation_status"],
            "contracts": contract_links,
        }
    exported_recipe_ids = sorted(
        item["recipe_id"] for item in executable
        if item.get("record_type") == "recipe"
    )
    linked_recipe_ids = sorted({
        recipe["recipe_id"]
        for link in links.values()
        for contract in link["contracts"]
        for recipe in contract.get("recipes", [])
    })
    operation_recipe_ids = sorted(item["recipe_id"] for item in operation_recipes)
    if sorted([*linked_recipe_ids, *operation_recipe_ids]) != exported_recipe_ids:
        raise ValueError("BMOPFTools recipe records are not completely pinned by the pair manifest")
    exported_property_suite_ids = sorted(
        item["property_suite_id"] for item in executable
        if item.get("record_type") == "property_suite"
    )
    linked_property_suite_ids = sorted({
        suite["property_suite_id"]
        for link in links.values()
        for contract in link["contracts"]
        for suite in contract.get("property_suites", [])
    })
    if linked_property_suite_ids != exported_property_suite_ids:
        raise ValueError("BMOPFTools property suites are not completely pinned by the pair manifest")
    identity = {
        "repository": "frederikgeth/BMOPFTools.jl",
        "revision": profile["revision"],
        "integration_profile_sha256": sha256_file(PROFILE),
        "finding_registry": {"sha256": sha256_file(finding_path), "finding_count": len(finding_codes)},
        "schema_version": manifest["schema_version"],
        "manifest_id": manifest["manifest_id"],
        "manifest_sha256": sha256_file(manifest_path),
        "corpus_sha256": sha256_file(corpus_path),
        "package": manifest["package"],
        "knowledge_ids": manifest["knowledge_ids"],
        "contract_ids": manifest["contract_ids"],
        "property_suite_ids": exported_property_suite_ids,
        "recipe_ids": exported_recipe_ids,
        "operation_recipes": sorted(operation_recipes, key=lambda value: value["recipe_id"]),
        "record_counts": dict(sorted(Counter(item["record_type"] for item in executable).items())),
    }
    return identity, links


def assemble(bmopf_root: Path) -> dict:
    bmopf, links = bmopf_identity(bmopf_root)
    pair = {
        "schema_version": SCHEMA_VERSION,
        "pair_id": "multi-graph-book--bmopftools-executable-knowledge-0.2.0",
        "book": book_identity(),
        "bmopftools": bmopf,
        "links": links,
    }
    pair["pair_sha256"] = sha256_bytes(canonical_json(pair).encode())
    return pair


def validate_committed(pair: dict) -> list[str]:
    errors: list[str] = []
    profile = load_profile()
    if pair.get("bmopftools", {}).get("revision") != profile["revision"]:
        errors.append("pair manifest package revision differs from the integration pin")
    if pair.get("bmopftools", {}).get("integration_profile_sha256") != sha256_file(PROFILE):
        errors.append("pair manifest integration profile hash is stale")
    finding_registry = pair.get("bmopftools", {}).get("finding_registry", {})
    if not SHA256.fullmatch(finding_registry.get("sha256", "")):
        errors.append("pair manifest lacks the full Finding registry hash")
    count = finding_registry.get("finding_count")
    if type(count) is not int or count < 0:
        errors.append("pair manifest Finding count is invalid")
    if pair.get("schema_version") != SCHEMA_VERSION:
        errors.append("pair manifest schema version drift")
    identity = dict(pair)
    observed_pair_hash = identity.pop("pair_sha256", "")
    if not SHA256.fullmatch(observed_pair_hash) or observed_pair_hash != sha256_bytes(canonical_json(identity).encode()):
        errors.append("pair manifest identity hash is invalid")
    if pair.get("book") != book_identity():
        errors.append("pair manifest book identity is stale")
    scientific_by_id = {item["knowledge_id"]: item for item in records(SCIENTIFIC)}
    links = pair.get("links", {})
    if set(links) != set(scientific_by_id):
        errors.append("pair manifest PSK coverage differs from the scientific export")
    for knowledge_id, scientific in scientific_by_id.items():
        link = links.get(knowledge_id, {})
        executable = scientific["executable"]
        contracts = link.get("contracts", [])
        if executable["implementation_status"] not in {"implemented", "not_applicable"}:
            errors.append(f"{knowledge_id}: executable status is neither implemented nor not_applicable")
        if link.get("implementation_status") != executable["implementation_status"]:
            errors.append(f"{knowledge_id}: implementation status differs across the pair")
        expected_repository = executable.get("repository")
        if link.get("repository") != expected_repository:
            errors.append(f"{knowledge_id}: executable repository differs across the pair")
        if [item.get("contract_id") for item in contracts] != executable["contract_ids"]:
            errors.append(f"{knowledge_id}: contract IDs differ across the pair")
        observed_findings = sorted({code for item in contracts for code in item.get("finding_codes", [])})
        if observed_findings != sorted(executable["finding_codes"]):
            errors.append(f"{knowledge_id}: Finding codes differ across the pair")
        observed_fixtures = sorted({value for item in contracts for value in item.get("fixture_ids", [])})
        if observed_fixtures != sorted(executable["fixture_ids"]):
            errors.append(f"{knowledge_id}: fixture IDs differ across the pair")
        if executable["implementation_status"] == "not_applicable" and (
            contracts or executable["contract_ids"] or executable["finding_codes"]
            or executable["related_finding_codes"] or executable["fixture_ids"]
        ):
            errors.append(f"{knowledge_id}: book-only knowledge has executable links")
        for contract in contracts:
            for suite in contract.get("property_suites", []):
                expected = set(suite.get("expected_finding_codes", []))
                if not expected.issubset(set(contract.get("finding_codes", []))):
                    errors.append(f"{knowledge_id}: property-suite Findings differ from its contract")
            for recipe in contract.get("recipes", []):
                if recipe.get("operation") != "check_contract":
                    errors.append(f"{knowledge_id}: recipe operation is not check_contract")
                expected = set(recipe.get("expected_finding_codes", []))
                if not expected.issubset(set(contract.get("finding_codes", []))):
                    errors.append(f"{knowledge_id}: recipe Findings differ from its contract")
    observed_recipe_ids = sorted({
        recipe.get("recipe_id")
        for link in links.values()
        for contract in link.get("contracts", [])
        for recipe in contract.get("recipes", [])
    } | {
        recipe.get("recipe_id")
        for recipe in pair.get("bmopftools", {}).get("operation_recipes", [])
    })
    if observed_recipe_ids != pair.get("bmopftools", {}).get("recipe_ids", []):
        errors.append("pair manifest recipe coverage differs from the BMOPFTools identity")
    observed_property_suite_ids = sorted({
        suite.get("property_suite_id")
        for link in links.values()
        for contract in link.get("contracts", [])
        for suite in contract.get("property_suites", [])
    })
    if observed_property_suite_ids != pair.get("bmopftools", {}).get("property_suite_ids", []):
        errors.append("pair manifest property-suite coverage differs from the BMOPFTools identity")
    package_operations = {"parse_case", "analyze_case", "verify_solution", "explain_finding"}
    for recipe in pair.get("bmopftools", {}).get("operation_recipes", []):
        if recipe.get("operation") not in package_operations:
            errors.append(f"{recipe.get('recipe_id')}: unsupported package operation recipe")
        if recipe.get("expected_status") != "completed":
            errors.append(f"{recipe.get('recipe_id')}: package operation recipe status is not completed")
        if recipe.get("knowledge_ids"):
            errors.append(f"{recipe.get('recipe_id')}: unlinked operation recipe claims PSK ownership")
    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--write", action="store_true")
    mode.add_argument("--check", action="store_true")
    parser.add_argument("--bmopf-root", type=Path)
    args = parser.parse_args()
    try:
        if args.write:
            if args.bmopf_root is None:
                parser.error("--write requires --bmopf-root")
            payload = assemble(args.bmopf_root.resolve())
            PAIR_MANIFEST.write_text(json.dumps(payload, indent=2, sort_keys=True, ensure_ascii=False) + "\n")
            print(f"wrote {PAIR_MANIFEST.relative_to(ROOT)}")
            return 0
        if not PAIR_MANIFEST.is_file():
            print("federated knowledge check failed: pair manifest is missing")
            return 1
        pair = json.loads(PAIR_MANIFEST.read_text())
        errors = validate_committed(pair)
        if args.bmopf_root is not None and pair != assemble(args.bmopf_root.resolve()):
            errors.append("pair manifest is stale against the supplied BMOPFTools checkout")
    except (OSError, KeyError, TypeError, ValueError, json.JSONDecodeError) as error:
        print(f"federated knowledge check failed: {error}")
        return 1
    if errors:
        print("federated knowledge check failed:")
        for error in errors:
            print(f"- {error}")
        return 1
    scope = "book snapshot"
    if args.bmopf_root is not None:
        scope += " and supplied BMOPFTools checkout"
    print(f"federated knowledge pair is valid against {scope}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
