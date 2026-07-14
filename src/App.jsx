import { useRef, useState } from 'react'
import {
  ArrowRight,
  BookOpenText,
  Box,
  Check,
  ChevronRight,
  Code2,
  Copy,
  Database,
  Download,
  ExternalLink,
  FileSearch,
  GitBranch,
  HardDriveDownload,
  Menu,
  Network,
  PackageCheck,
  ShieldCheck,
  TestTube2,
  X,
} from 'lucide-react'
import heroImage from './assets/workbench-hero.webp'
import './index.css'

const agentPrompt = 'Set up and tailor this PZ Modding Workbench for my machine. Read AGENT-SETUP.md first, inspect my actual Project Zomboid, Steam, mod-source, server, ZombieBuddy, and Codex environment, and preserve all existing projects and instructions. Install the bundled Project Zomboid skill, configure the local workbench, add useful machine-specific mod and server profiles, build its private search index, run its validation, and report exactly what you changed and anything you could not verify. Do not modify live game or server files.'

const release = {
  version: '1.1.0',
  assetUrl: 'https://github.com/adventure-gpt/pz-modding-workbench/releases/download/v1.1.0/PZ-Modding-Workbench-1.1.0.zip',
  sha256: '1bc145c61bb30874c955c4d4aa392e565de313f62c5128cc9a6486c2275d2199',
  bytes: 18896487,
}

const capabilities = [
  {
    icon: FileSearch,
    title: 'Exact-build research',
    text: 'Indexes vanilla Lua, scripts, local mods, generated catalogs, and decompiled Java from the game build on your machine.',
  },
  {
    icon: Network,
    title: 'Runtime and authority maps',
    text: 'Keeps main menu, single-player, client, hosted child server, and dedicated server behavior separate during design and debugging.',
  },
  {
    icon: TestTube2,
    title: 'Risk-sized verification',
    text: 'Routes changes through static checks, disposable installs, real boots, multiplayer matrices, persistence, performance, and release gates.',
  },
  {
    icon: PackageCheck,
    title: 'Workshop discipline',
    text: 'Tracks source identity, Mod IDs, Java policy, version alignment, test evidence, rollback points, and upload-tree hygiene.',
  },
]

const documentation = [
  ['Core protocols', 'Evidence, research, test selection, release, servers, and continuous improvement.'],
  ['Vanilla catalogs', 'Lua events, script definitions, Java packages, bridges, public contracts, and runtime surfaces.'],
  ['Domain playbooks', 'Crafting, building, fluids, inventories, UI, vehicles, physics, persistence, content, and localization.'],
  ['ZombieBuddy', 'Optional exact-binary decompilation, transformer behavior, exposure, signing, testing, and upstream references.'],
]

function formatBytes(bytes) {
  return `${(bytes / 1024 / 1024).toFixed(1)} MB`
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
        <button className="icon-button mobile-menu" type="button" onClick={() => setMenuOpen((open) => !open)} aria-label="Toggle navigation" aria-expanded={menuOpen}>
          {menuOpen ? <X /> : <Menu />}
        </button>
        <nav className={menuOpen ? 'nav-links open' : 'nav-links'} aria-label="Primary navigation">
          <a href="#setup" onClick={() => setMenuOpen(false)}>Setup</a>
          <a href="#capabilities" onClick={() => setMenuOpen(false)}>Capabilities</a>
          <a href="#documentation" onClick={() => setMenuOpen(false)}>Documentation</a>
          <a href="https://github.com/adventure-gpt/pz-modding-workbench" target="_blank" rel="noreferrer">GitHub <ExternalLink size={14} /></a>
        </nav>
      </header>

      <main id="top">
        <section className="hero" style={{ backgroundImage: `url(${heroImage})` }}>
          <div className="hero-scrim" />
          <div className="hero-content">
            <div className="status-line"><span className="status-dot" /> Open source | MIT | Build 42 baseline</div>
            <h1>PZ Modding Workbench</h1>
            <p className="hero-copy">A portable Codex engineering environment for Project Zomboid mods of any size, language, runtime, or domain.</p>
            <div className="hero-actions">
              <a className="primary-action" href={release.assetUrl}>
                <Download size={20} /> Download ZIP
              </a>
              <a className="secondary-action" href="https://github.com/adventure-gpt/pz-modding-workbench" target="_blank" rel="noreferrer">
                <GitBranch size={19} /> View source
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
          <a className="hero-next" href="#setup"><span>How setup works</span><ChevronRight /></a>
        </section>

        <section className="installed-band" id="setup">
          <div className="section-inner installed-layout">
            <div className="section-heading">
              <span className="eyebrow">One portable ZIP</span>
              <h2>Extract it, then let Codex fit it to your machine.</h2>
              <p>The package contains the full workbench and a setup contract. Your agent discovers the real environment, preserves existing instructions, and validates its own configuration.</p>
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
              <li><span>01</span><div><strong>Extract somewhere permanent</strong><p>Keep the ZIP contents together. No setup executable or administrator access is required.</p></div></li>
              <li><span>02</span><div><strong>Open the folder in Codex</strong><p>Paste the prompt above, or the identical prompt in <code>START-HERE.txt</code>.</p></div></li>
              <li><span>03</span><div><strong>Let the agent investigate</strong><p>It finds the game, Steam libraries, authored sources, servers, existing instructions, tools, and optional ZombieBuddy installation.</p></div></li>
              <li><span>04</span><div><strong>Review the setup report</strong><p>Codex reports every path, profile, skill change, validation result, and unresolved ambiguity before you continue.</p></div></li>
            </ol>
          </div>
        </section>

        <section className="capabilities-band" id="capabilities">
          <div className="section-inner">
            <div className="section-heading horizontal">
              <div><span className="eyebrow">Any mod, one discipline</span><h2>Coverage without hardcoded project assumptions.</h2></div>
              <p>Lua-only mods, ZombieBuddy Java, UI, recipes, world content, tiles, audio, localization, servers, vehicles, networking, and Workshop releases share one evidence model.</p>
            </div>
            <div className="capability-grid">
              {capabilities.map(({ icon: Icon, title, text }, index) => (
                <article className="capability" key={title}>
                  <div className={`capability-icon tone-${index}`}><Icon /></div>
                  <h3>{title}</h3>
                  <p>{text}</p>
                </article>
              ))}
            </div>
          </div>
        </section>

        <section className="documentation-band" id="documentation">
          <div className="section-inner docs-layout">
            <div className="docs-console" aria-label="Example workbench commands">
              <div className="console-bar"><span /><span /><span /><b>PowerShell</b></div>
              <pre><code><em>PS</em> pz-workbench.ps1 begin -Task "Fix MP desync" -Mod MyMod{`\n`}<em>PS</em> pz-workbench.ps1 search -Query "sendClientCommand vehicle"{`\n`}<em>PS</em> pz-workbench.ps1 contract -ClassName zombie.vehicles.BaseVehicle{`\n`}<em>PS</em> pz-workbench.ps1 test-mod -Mod MyMod{`\n`}<span>OK evidence captured | exact build indexed | turn open</span></code></pre>
            </div>
            <div className="docs-copy">
              <span className="eyebrow">Documentation included</span>
              <h2>Large enough to be useful. Structured enough to stay usable.</h2>
              <div className="doc-rows">
                {documentation.map(([title, text]) => <div className="doc-row" key={title}><BookOpenText /><div><strong>{title}</strong><p>{text}</p></div></div>)}
              </div>
              <a className="text-link" href="https://github.com/adventure-gpt/pz-modding-workbench/tree/main/workbench/docs" target="_blank" rel="noreferrer">Browse the documentation <ArrowRight /></a>
            </div>
          </div>
        </section>

        <section className="trust-band">
          <div className="section-inner trust-grid">
            <div><HardDriveDownload /><strong>Local by design</strong><p>Your game, source, logs, decompilation, and search database remain on your machine.</p></div>
            <div><Database /><strong>Reproducible evidence</strong><p>JAR hashes, tree fingerprints, generated catalogs, and task records make stale assumptions visible.</p></div>
            <div><Code2 /><strong>Open implementation</strong><p>MIT licensed source, packaging scripts, website, tests, and documentation.</p></div>
            <div><Box /><strong>Reversible integration</strong><p>The removal script deletes only its managed skill and AGENTS block, preserving projects and unrelated instructions.</p></div>
          </div>
        </section>

        <section className="final-band">
          <div className="section-inner final-layout">
            <div><span className="eyebrow">Version {release.version}</span><h2>Put the exact game build in the loop.</h2><p>Windows 10/11 x64. Project Zomboid and Codex are installed separately. Extract the ZIP, open its folder in Codex, and paste the included setup prompt.</p></div>
            <a className="primary-action light" href={release.assetUrl}><Download /> Download ZIP</a>
          </div>
        </section>
      </main>

      <footer><div className="section-inner footer-inner"><span>PZ Modding Workbench</span><span>Independent community tooling | Not affiliated with The Indie Stone</span><a href="https://github.com/adventure-gpt/pz-modding-workbench/blob/main/LICENSE">MIT License</a></div></footer>
    </div>
  )
}

export default App
