import React, {useState} from 'react';
import clsx from 'clsx';
import Link from '@docusaurus/Link';
import Layout from '@theme/Layout';
import CodeBlock from '@theme/CodeBlock';
import styles from './index.module.css';

type InstallTab = 'pixi' | 'source';
type ExampleTab = 'filter' | 'simd' | 'sql';

const INSTALL_COMMANDS: Record<InstallTab, {label: string; command: string}> = {
  pixi: {
    label: 'Pixi',
    command:
      'pixi add -c https://conda.modular.com/max -c conda-forge -c https://repo.prefix.dev/modular-community polars-mojo',
  },
  source: {
    label: 'Source',
    command: 'git clone https://github.com/ethqnol/polars-mojo.git && cd polars-mojo && pixi run tests',
  },
};

const CODE_EXAMPLES: Record<
  ExampleTab,
  {label: string; filename: string; code: string}
> = {
  filter: {
    label: 'Filter & Join',
    filename: 'analytics.mojo',
    code: `from molars import DataFrame

def main() raises:
    var orders = DataFrame.read_csv("orders.csv", try_parse_dates=True)
    var users = DataFrame.read_parquet("users.parquet")

    var recent = orders.filter((orders["total"] > 100.0) & orders["dt"].is_not_null())
    var merged = recent.join(users, left_on="user_id", right_on="id", how="left")
    var ranked = merged.sort(["dt", "total"], [False, True], nulls_last=True)

    print(ranked.head(10))`,
  },
  simd: {
    label: 'SIMD & Closures',
    filename: 'kernels.mojo',
    code: `from molars import DataFrame

def main() raises:
    var df = DataFrame.read_parquet("metrics.parquet")
    var latency = df["latency_ms"]

    print("mean:", latency.mean(), "std:", latency.std())
    var scaled = (latency * 1.05) + 2.0

    var threshold = 50.0
    def clamp_ms(x: Float64) raises {imm threshold} -> Float64:
        return threshold if x > threshold else x

    var bounded = latency.apply(clamp_ms)`,
  },
  sql: {
    label: 'SQL & Temporal',
    filename: 'queries.mojo',
    code: `from molars import DataFrame

def main() raises:
    var df = DataFrame.sql(
        "SELECT region, AVG(amount) AS avg_amt, COUNT(*) AS n "
        + "FROM sales GROUP BY region ORDER BY avg_amt DESC",
        "sales",
        "sales.parquet",
    )

    var events = DataFrame.read_csv("events.csv", try_parse_dates=True)
    print("first event:", events["created_at"].get_datetime_iso(0))`,
  },
};

const ARROW_TYPES = [
  {code: 'g', arrow: 'Float64', mojo: 'as_float64_ptr(), get_float64()'},
  {code: 'f', arrow: 'Float32', mojo: 'as_float32_ptr(), get_float32()'},
  {code: 'l', arrow: 'Int64', mojo: 'as_int64_ptr(), get_int64()'},
  {code: 'i', arrow: 'Int32', mojo: 'as_int32_ptr(), get_int32()'},
  {code: 'b', arrow: 'Boolean', mojo: 'get_bool(), to_bool_series()'},
  {code: 'u / U / vu', arrow: 'Utf8 / StringView', mojo: 'get_string()'},
  {code: 'tdD', arrow: 'Date32', mojo: 'as_date32_ptr(), get_date_iso()'},
  {code: 'ts*', arrow: 'Timestamp', mojo: 'as_timestamp_ptr(), get_datetime_iso()'},
  {code: 'tD*', arrow: 'Duration', mojo: 'as_duration_ptr(), get_duration_string()'},
];

const DOC_GUIDES = [
  {
    to: '/docs/getting-started',
    title: 'Getting Started',
    desc: 'Installation via Pixi or source, linker flags, and a complete first program.',
  },
  {
    to: '/docs/dataframe',
    title: 'DataFrame API',
    desc: 'CSV and Parquet I/O, slicing, filter, sort, join, null handling, and GroupBy.',
  },
  {
    to: '/docs/series',
    title: 'Series API & SIMD',
    desc: 'Buffer pointers, BooleanSeries, comparisons, temporal accessors, and apply closures.',
  },
  {
    to: '/docs/sql',
    title: 'SQL Engine',
    desc: 'Pushdown SQL queries over CSV and Parquet files with Polars SQLContext.',
  },
  {
    to: '/docs/arrow-abi',
    title: 'Arrow C Data Interface',
    desc: 'ArrowArray and ArrowSchema layouts, RAII release callbacks, and format codes.',
  },
  {
    to: '/docs/architecture',
    title: 'Architecture & Memory',
    desc: 'Ownership lifecycle between Rust and Mojo and the C ABI symbol boundary.',
  },
  {
    to: '/docs/api-reference',
    title: 'API Reference',
    desc: 'Auto-generated struct, trait, and method signatures extracted by mojo doc.',
  },
];

export default function Home(): JSX.Element {
  const [installTab, setInstallTab] = useState<InstallTab>('pixi');
  const [exampleTab, setExampleTab] = useState<ExampleTab>('filter');
  const [copied, setCopied] = useState(false);

  const activeInstall = INSTALL_COMMANDS[installTab];
  const activeExample = CODE_EXAMPLES[exampleTab];

  const handleCopy = async () => {
    try {
      await navigator.clipboard.writeText(activeInstall.command);
      setCopied(true);
      setTimeout(() => setCopied(false), 1800);
    } catch {
      setCopied(false);
    }
  };

  return (
    <Layout
      title="Native Polars DataFrames for Mojo"
      description="Zero-copy Polars DataFrame bindings for Mojo via the Apache Arrow C Data Interface."
    >
      <main className={styles.page}>
        <section className={styles.hero} aria-labelledby="hero-heading">
          <div className={styles.heroIntro}>
            <h1 id="hero-heading" className={styles.heroTitle}>
              Polars DataFrames in native Mojo.
            </h1>
            <p className={styles.heroLead}>
              <code>molars</code> binds the Rust Polars engine directly to Mojo over the Apache
              Arrow C Data Interface. Ingest CSV and Parquet, run SQL, filter, sort, and join
              tables, and execute SIMD column kernels without a Python runtime.
            </p>

            <div className={styles.actions}>
              <Link className={styles.primaryBtn} to="/docs/getting-started">
                Read the docs
              </Link>
              <Link className={styles.secondaryBtn} to="/docs/api-reference">
                API reference
              </Link>
            </div>

            <div className={styles.installBox}>
              <div className={styles.installHeader}>
                <div className={styles.tabGroup} role="tablist" aria-label="Install method">
                  {(['pixi', 'source'] as InstallTab[]).map((key) => (
                    <button
                      key={key}
                      type="button"
                      role="tab"
                      aria-selected={installTab === key}
                      className={clsx(
                        styles.tabBtn,
                        installTab === key && styles.tabBtnActive,
                      )}
                      onClick={() => {
                        setInstallTab(key);
                        setCopied(false);
                      }}
                    >
                      {INSTALL_COMMANDS[key].label}
                    </button>
                  ))}
                </div>
                <button
                  type="button"
                  className={styles.copyBtn}
                  onClick={handleCopy}
                  aria-label="Copy install command"
                >
                  {copied ? 'Copied' : 'Copy'}
                </button>
              </div>
              <pre className={styles.installCmd}>
                <code>{activeInstall.command}</code>
              </pre>
            </div>
          </div>

          <div className={styles.workbench}>
            <div className={styles.workbenchBar}>
              <div className={styles.tabGroup} role="tablist" aria-label="Mojo code examples">
                {(['filter', 'simd', 'sql'] as ExampleTab[]).map((key) => (
                  <button
                    key={key}
                    type="button"
                    role="tab"
                    aria-selected={exampleTab === key}
                    className={clsx(
                      styles.tabBtn,
                      exampleTab === key && styles.tabBtnActive,
                    )}
                    onClick={() => setExampleTab(key)}
                  >
                    {CODE_EXAMPLES[key].label}
                  </button>
                ))}
              </div>
              <span className={styles.workbenchMeta}>{activeExample.filename}</span>
            </div>
            <div className={styles.workbenchCode}>
              <CodeBlock language="mojo">{activeExample.code}</CodeBlock>
            </div>
          </div>
        </section>

        <section className={styles.section} aria-labelledby="pipeline-heading">
          <h2 id="pipeline-heading" className={styles.sectionTitle}>
            Zero-copy FFI pipeline
          </h2>
          <div className={styles.pipelineGrid}>
            <div className={styles.pipelineStep}>
              <h3 className={styles.stepTitle}>Polars Engine</h3>
              <p className={styles.stepBody}>
                <code>libpolars_ffi</code> runs multithreaded CSV/Parquet I/O,{' '}
                <code>SQLContext</code> plans, joins, sorts, and grouped aggregations in Rust.
              </p>
            </div>
            <div className={styles.pipelineStep}>
              <h3 className={styles.stepTitle}>Arrow C StructArray</h3>
              <p className={styles.stepBody}>
                Tables align into single-chunk buffers and export via <code>ArrowArray</code> and{' '}
                <code>ArrowSchema</code> pointers with validity bitmaps.
              </p>
            </div>
            <div className={styles.pipelineStep}>
              <h3 className={styles.stepTitle}>ManagedArrowTable</h3>
              <p className={styles.stepBody}>
                Mojo tracks pointer ownership with RAII and triggers Rust release callbacks inside{' '}
                <code>__deinit__</code> when tables leave scope.
              </p>
            </div>
            <div className={styles.pipelineStep}>
              <h3 className={styles.stepTitle}>Series &amp; SIMD</h3>
              <p className={styles.stepBody}>
                <code>Series</code> reads typed pointers and runs{' '}
                <code>std.algorithm.vectorize</code> reductions, arithmetic, and pure Mojo{' '}
                <code>apply</code> closures.
              </p>
            </div>
          </div>
        </section>

        <section className={styles.sectionLast} aria-labelledby="coverage-heading">
          <div className={styles.lowerGrid}>
            <div>
              <h2 id="coverage-heading" className={styles.sectionTitle}>
                Supported Arrow types
              </h2>
              <div className={styles.tableWrap}>
                <table className={styles.typeTable}>
                  <thead>
                    <tr>
                      <th scope="col">Format</th>
                      <th scope="col">Arrow Type</th>
                      <th scope="col">Mojo Accessor</th>
                    </tr>
                  </thead>
                  <tbody>
                    {ARROW_TYPES.map((row) => (
                      <tr key={row.code}>
                        <td className={styles.codeCell}>{row.code}</td>
                        <td className={styles.typeNameCell}>{row.arrow}</td>
                        <td className={styles.accessorCell}>{row.mojo}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </div>

            <div>
              <h2 className={styles.sectionTitle}>Documentation</h2>
              <div className={styles.docList}>
                {DOC_GUIDES.map((guide) => (
                  <Link key={guide.to} className={styles.docLink} to={guide.to}>
                    <span className={styles.docLinkTitle}>{guide.title}</span>
                    <span className={styles.docLinkDesc}>{guide.desc}</span>
                  </Link>
                ))}
              </div>
            </div>
          </div>
        </section>
      </main>
    </Layout>
  );
}
