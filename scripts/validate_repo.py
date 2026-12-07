"""Static dependency check only; not a Dataform/BigQuery compiler."""
from pathlib import Path
import re, csv
root=Path(__file__).resolve().parents[1]
files=list((root/'definitions').rglob('*.sqlx'))
names={p.stem:p for p in files}
assert len(names)==len(files), 'Duplicate action name'
graph={}
for name,p in names.items():
    s=p.read_text(encoding='utf-8')
    assert s.startswith('config {'), name
    refs=set(re.findall(r'ref\("([^\"]+)"\)',s))
    explicit=re.search(r'"dependencies"\s*:\s*\[([^\]]*)\]',s)
    if explicit: refs.update(re.findall(r'"([^\"]+)"',explicit.group(1)))
    assert refs <= names.keys(), (name,refs-names.keys())
    graph[name]=refs
visited=set(); visiting=set()
def dfs(n):
    assert n not in visiting, f'Cycle: {n}'
    if n in visited: return
    visiting.add(n)
    for r in graph[n]: dfs(r)
    visiting.remove(n);visited.add(n)
for n in graph: dfs(n)
with (root/'sample_data/product_catalog.csv').open() as f: rows=list(csv.DictReader(f))
assert len(rows)==24 and len({r['product_id'] for r in rows})==24
assert all(r['product_id'] in names['raw_products'].read_text() for r in rows)
assert '"uniqueKey": ["event_id"]' in names['fact_web_event'].read_text()
assert 'assert_order_line_integrity' in graph['fact_order_line']
with (root/'docs/LINEAGE.csv').open() as f:
    expected={(r['upstream_action'],r['downstream_action']) for r in csv.DictReader(f)}
assert expected=={(r,n) for n,refs in graph.items() for r in refs}, 'Lineage CSV drift'
print(f'PASS: {len(files)} SQLX actions, {sum(map(len,graph.values()))} dependency edges, acyclic graph, 24 catalog keys, incremental key and quality gate present.')
