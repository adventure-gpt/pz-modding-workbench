import { fireEvent, render, screen, waitFor } from '@testing-library/react'
import { beforeEach, describe, expect, test, vi } from 'vitest'
import App from './App.jsx'

describe('public ZIP download page', () => {
  beforeEach(() => {
    Object.defineProperty(navigator, 'clipboard', {
      configurable: true,
      value: { writeText: vi.fn().mockResolvedValue(undefined) },
    })
  })

  test('renders the agent-configured ZIP download', () => {
    render(<App />)
    expect(screen.getByRole('heading', { name: 'PZ Modding Workbench' })).toBeInTheDocument()
    expect(screen.getAllByRole('link', { name: /download zip/i })).toHaveLength(2)
    expect(screen.getByText('No installer')).toBeInTheDocument()
    expect(screen.getByText('Agent-configured')).toBeInTheDocument()
    expect(screen.getByText('Never implicit')).toBeInTheDocument()
  })

  test('describes local-only source indexing', () => {
    render(<App />)
    expect(screen.getByText(/remain on your machine/i)).toBeInTheDocument()
  })

  test('links directly to the versioned ZIP release', () => {
    render(<App />)
    for (const link of screen.getAllByRole('link', { name: /download zip/i })) {
      expect(link).toHaveAttribute(
        'href',
        'https://github.com/adventure-gpt/pz-modding-workbench/releases/download/v1.3.0/PZ-Modding-Workbench-1.3.0.zip',
      )
    }
  })

  test('copies the complete agent setup prompt', async () => {
    render(<App />)
    fireEvent.click(screen.getByRole('button', { name: 'Copy setup prompt' }))
    await waitFor(() => expect(navigator.clipboard.writeText).toHaveBeenCalledTimes(1))
    expect(navigator.clipboard.writeText.mock.calls[0][0]).toMatch(/Read AGENT-SETUP\.md first/)
    expect(navigator.clipboard.writeText.mock.calls[0][0]).toMatch(/Do not control the game unless I explicitly approve/)
    expect(await screen.findByText('Copied')).toBeInTheDocument()
  })
})
