import { useRef, useState } from 'react'
import {
  ArrowRight,
  BookOpenText,
  Check,
  Code2,
  Copy,
  Database,
  Download,
  ExternalLink,
  FileSearch,
  Gamepad2,
  GitBranch,
  HardDriveDownload,
  Layers3,
  Menu,
  Network,
  PackageCheck,
  ShieldCheck,
  TestTube2,
  X,
} from 'lucide-react'
import heroImage from './assets/workbench-hero.webp'
import './index.css'

const agentPrompt = 'Set up and tailor this PZ Modding Workbench for my machine. Read AGENT-SETUP.md first, inspect my actual Project Zomboid, Steam, mod-source, server, ZombieBuddy, and Codex environment, and preserve all existing projects and instructions. Install the bundled Project Zomboid skills, configure the local workbench, add useful machine-specific mod and server profiles, build its private search index, run its validation, and report exactly what you changed and anything you could not verify. Do not modify live game or server files. Do not control the game unless I explicitly approve an interactive test.'

const release = {
  version: '1.3.0',
  assetUrl: 'https://github.com/adventure-gpt/pz-modding-workbench/releases/download/v1.3.0/PZ-Modding-Workbench-1.3.0.zip',
  sha256: 'fb199443255d0440cd185d3f7eac2a1c71c01d70b683920df66495b4d9ca9f64',
  bytes: 38299957,
}

const capabilities = [
  {
    icon: FileSearch,
    number: '01',
    title: 'Interrogate the exact build',
    text: 'Search vanilla Lua, scripts, local mods, generated catalogs, and decompiled Java from the installation you actually run.',
  },
  {
    icon: Network,
    number: '02',
    title: 'Keep runtimes separate',
    text: 'Model main menu, single-player, clients, hosted child servers, dedicated servers, ownership, and persistence as distinct surfaces.',
  },
  {
    icon: TestTube2,
    number: '03',
    title: 'Test to the risk',
    text: 'Choose static, disposable, boot, multiplayer, reload, migration, performance, and release checks before changing code.',
  },
  {
    icon: PackageCheck,
    number: '04',
    title: 'Ship with a paper trail',
    text: 'Track Mod IDs, Java policy, versions, evidence, rollback points, Workshop trees, and unresolved runtime risk.',
  },
]

const documentation = [
  ['Operating protocols', 'Research, evidence grading, test selection, servers, releases, and retrospectives.'],
  ['Exact-build catalogs', 'Lua symbols and events, script definitions, Java packages, bridges, contracts, and runtime surfaces.'],
  ['Domain playbooks', 'Crafting, building, inventories, UI, vehicles, physics, persistence, content, assets, and localization.'],
  ['Optional integrations', 'ZombieBuddy analysis, disposable-server MCP control, and explicitly approved interactive game testing.'],
]

function formatBytes(bytes) {
  return bytes > 0 ? `${(bytes / 1024 / 1024).toFixed(1)} MB` : 'Portable ZIP'
}

function App() {
  const [menuOpen, setMenuOpen] = useState(false)
  const [copyStatus, setCopyStatus] = useState('idle')
  const promptRef = useRef(null)

  const copyAgentPrompt = async () => {
    let success = false
    if (navigator.clipboard?.writeText) {
      try {
        await navigator.clipboard.writeText(agentPrompt)
        success = true
      } catch {
        success = false
      }
    }
    if (!success) {
      const field = document.createElement('textarea')
      field.value = agentPrompt
      field.setAttribute('readonly', '')
      field.style.position = 'fixed'
      field.style.opacity = '0'
      document.body.appendChild(field)
      field.select()
      success = document.execCommand('copy')
      field.remove()
    }
    if (!success && promptRef.current) {
      const selection = window.getSelection()
      const range = document.createRange()
      range.selectNodeContents(promptRef.current)
      selection.removeAllRanges()
      selection.addRange(range)
      setCopyStatus('selected')
    } else if (success) {
      setCopyStatus('copied')
    }
    window.setTimeout(() => setCopyStatus('idle'), 2200)
  }

  return (
    <div className="site-shell">
      <header className="site-header">
        <a className="brand" href="#top" aria-label="PZ Modding Workbench home">
          <img src="/icons/icon-192.png" alt="" />
          <span>PZ Modding Workbench</span>
        </a>
        <button
          className="icon-button mobile-menu"
          type="button"
          onClick={() => setMenuOpen((open) => !open)}
          aria-label="Toggle navigation"
          aria-expanded={menuOpen}
        >
          {menuOpen ? <X /> : <Menu />}
        </button>
        <nav className={menuOpen ? 'nav-links open' : 'nav-links'} aria-label="Primary navigation">
          <a href="#setup" onClick={() => setMenuOpen(false)}>Setup</a>
          <a href="#method" onClick={() => setMenuOpen(false)}>Method</a>
          <a href="#game-testing" onClick={() => setMenuOpen(false)}>Game testing</a>
          <a href="#documentation" onClick={() => setMenuOpen(false)}>Docs</a>
          <a href="https://github.com/adventure-gpt/pz-modding-workbench" target="_blank" rel="noreferrer">
            GitHub <ExternalLink size={14} />
          </a>
        </nav>
      </header>

      <main id="top">
        <section className="hero">
          <div className="hero-copy-block">
            <div className="status-line"><span className="status-dot" /> Release {release.version} · Build 42.20 baseline</div>
            <h1>PZ Modding Workbench</h1>
            <p className="hero-kicker">Build against the game you actually run.</p>
            <p className="hero-copy">
              A local Codex workbench for evidence-first Project Zomboid mod engineering—from an exact API lookup to a multiplayer release gate.
            </p>
            <div className="hero-actions">
              <a className="primary-action" href={release.assetUrl}>
                <Download size={20} /> Download ZIP
              </a>
              <a className="secondary-action" href="https://github.com/adventure-gpt/pz-modding-workbench" target="_blank" rel="noreferrer">
                <GitBranch size={19} /> Inspect the source
              </a>
            </div>
            <div className="release-line">
              <span>v{release.version}</span>
              <span>{formatBytes(release.bytes)}</span>
              <span>No installer</span>
              <span>Agent-configured</span>
            </div>
            <div className="checksum" title={release.sha256}><ShieldCheck size={15} /> SHA-256: {release.sha256}</div>
          </div>
          <div className="hero-visual" style={{ backgroundImage: `url(${heroImage})` }}>
            <div className="visual-label top"><span>Evidence stack</span><strong>source → runtime → claim</strong></div>
            <div className="visual-label bottom"><span>Optional game control</span><strong>explicit approval required</strong></div>
          </div>
        </section>

        <section className="proof-strip" aria-label="Workbench principles">
          <div><strong>Local-first</strong><span>Source and logs stay on your machine</span></div>
          <div><strong>Exact-build</strong><span>Installed code outranks remembered APIs</span></div>
          <div><strong>Runtime-aware</strong><span>SP, hosted, dedicated, and clients stay distinct</span></div>
          <div><strong>Reversible</strong><span>Managed integration has a narrow removal path</span></div>
        </section>

        <section className="setup-band" id="setup">
          <div className="section-inner setup-layout">
            <div className="section-heading">
              <span className="eyebrow">Setup without an installer</span>
              <h2>One ZIP. One inspection. No guessed paths.</h2>
              <p>
                Extract the package and let Codex map it to your Steam libraries, exact game build, authored mod sources, server profiles, dependencies, and existing instructions.
              </p>
              <div className="prompt-panel">
                <div className="prompt-header">
                  <strong>Agent setup prompt</strong>
                  <button type="button" className="copy-button" onClick={copyAgentPrompt} aria-label="Copy setup prompt">
                    {copyStatus === 'idle' ? <Copy /> : <Check />}
                    {copyStatus === 'copied' ? 'Copied' : copyStatus === 'selected' ? 'Press Ctrl+C' : 'Copy'}
                  </button>
                </div>
                <p ref={promptRef}>{agentPrompt}</p>
              </div>
            </div>
            <ol className="install-list">
              <li><span>01</span><div><strong>Extract somewhere permanent</strong><p>The workbench is portable. Administrator access and a setup executable are not required.</p></div></li>
              <li><span>02</span><div><strong>Open the folder in Codex</strong><p>Paste the prompt above or use the identical text in <code>START-HERE.txt</code>.</p></div></li>
              <li><span>03</span><div><strong>Review what Codex discovers</strong><p>Existing projects and instructions are preserved; ambiguity is reported instead of silently guessed.</p></div></li>
              <li><span>04</span><div><strong>Start with a verified baseline</strong><p>Health checks, local profiles, the private search index, and both bundled skills are validated before handoff.</p></div></li>
            </ol>
          </div>
        </section>

        <section className="method-band" id="method">
          <div className="section-inner">
            <div className="section-heading horizontal">
              <div><span className="eyebrow">The engineering loop</span><h2>Claims should be smaller than the evidence beneath them.</h2></div>
              <p>
                The workbench keeps investigation, implementation, runtime proof, and release hygiene connected without pretending a mock or a successful boot proves everything.
              </p>
            </div>
            <div className="capability-grid">
              {capabilities.map(({ icon: Icon, number, title, text }) => (
                <article className="capability" key={title}>
                  <div className="capability-top"><span>{number}</span><Icon /></div>
                  <h3>{title}</h3>
                  <p>{text}</p>
                </article>
              ))}
            </div>
          </div>
        </section>

        <section className="testing-band" id="game-testing">
          <div className="section-inner testing-layout">
            <div className="testing-intro">
              <span className="eyebrow pale">Optional interactive testing</span>
              <Gamepad2 aria-hidden="true" />
              <h2>The game stays yours.</h2>
              <p>
                Version 1.3 bundles a companion skill that can drive a real Project Zomboid test—but only after you explicitly approve game control for that test.
              </p>
              <div className="consent-stamp"><ShieldCheck /><span><strong>Never implicit</strong>Declining keeps the manual test path fully available.</span></div>
            </div>
            <div className="testing-details">
              <div className="testing-card">
                <span className="card-number">Before control</span>
                <h3>Agree on the test profile</h3>
                <ul>
                  <li>SP, hosted, dedicated, or two-client surface</li>
                  <li>Disposable world or explicitly named save</li>
                  <li>Sandbox settings and zombie-dependent coverage</li>
                  <li>Debug/admin authority, expected result, and stop conditions</li>
                </ul>
              </div>
              <div className="testing-card">
                <span className="card-number">During the run</span>
                <h3>Prove actions, not inputs</h3>
                <ul>
                  <li>Fresh Steam F12 frames when Java capture goes stale</li>
                  <li>Before, intermediate, and after checkpoints</li>
                  <li>Debug zombie fixtures only when relevant and authorized</li>
                  <li>No claim of movement, authority, or success without observation</li>
                </ul>
              </div>
            </div>
          </div>
        </section>

        <section className="documentation-band" id="documentation">
          <div className="section-inner docs-layout">
            <div className="docs-console" aria-label="Example workbench commands">
              <div className="console-bar"><span /><span /><span /><b>PowerShell · evidence turn</b></div>
              <pre><code><em>PS</em> pz-workbench.ps1 begin -Task "Fix MP desync" -Mod MyMod{`\n`}<em>PS</em> pz-workbench.ps1 search -Query "sendClientCommand vehicle"{`\n`}<em>PS</em> pz-workbench.ps1 contract -ClassName zombie.vehicles.BaseVehicle{`\n`}<em>PS</em> pz-workbench.ps1 test-mod -Mod MyMod{`\n`}<span>OK exact build indexed · runtime boundaries recorded</span></code></pre>
            </div>
            <div className="docs-copy">
              <span className="eyebrow">Documentation included</span>
              <h2>A field manual, not a prompt dump.</h2>
              <div className="doc-rows">
                {documentation.map(([title, text]) => (
                  <div className="doc-row" key={title}><BookOpenText /><div><strong>{title}</strong><p>{text}</p></div></div>
                ))}
              </div>
              <a className="text-link" href="https://github.com/adventure-gpt/pz-modding-workbench/tree/main/workbench/docs" target="_blank" rel="noreferrer">
                Browse the documentation <ArrowRight />
              </a>
            </div>
          </div>
        </section>

        <section className="trust-band">
          <div className="section-inner trust-grid">
            <div><HardDriveDownload /><strong>Local by design</strong><p>Your source, logs, game files, decompilation, and search database remain on your machine.</p></div>
            <div><Database /><strong>Evidence you can revisit</strong><p>Fingerprints, generated catalogs, test selections, and retrospectives make stale assumptions visible.</p></div>
            <div><Layers3 /><strong>Two skills, one boundary</strong><p>The engineering skill may offer game testing; only your explicit approval unlocks the companion.</p></div>
            <div><Code2 /><strong>Open and reversible</strong><p>MIT-licensed source and tests, with removal limited to managed skills and the managed instructions block.</p></div>
          </div>
        </section>

        <section className="final-band">
          <div className="section-inner final-layout">
            <div><span className="eyebrow pale">Version {release.version}</span><h2>Put the exact game build in the loop.</h2><p>Windows 10/11 x64. Project Zomboid and Codex are installed separately.</p></div>
            <a className="primary-action light" href={release.assetUrl}><Download /> Download ZIP</a>
          </div>
        </section>
      </main>

      <footer>
        <div className="section-inner footer-inner">
          <span>PZ Modding Workbench</span>
          <span>Independent community tooling · Not affiliated with The Indie Stone</span>
          <a href="https://github.com/adventure-gpt/pz-modding-workbench/blob/main/LICENSE">MIT License</a>
        </div>
      </footer>
    </div>
  )
}

export default App
