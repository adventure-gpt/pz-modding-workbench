import { render, screen } from '@testing-library/react'
import { describe, expect, test } from 'vitest'
import App from './App.jsx'

describe('public download page', () => {
  test('renders a download without requiring an account', () => {
    render(<App />)
    expect(screen.getByRole('heading', { name: 'PZ Modding Workbench' })).toBeInTheDocument()
    expect(screen.getByRole('link', { name: /download for windows/i })).toBeInTheDocument()
    expect(screen.getByText('No account required')).toBeInTheDocument()
  })

  test('describes local-only source indexing', () => {
    render(<App />)
    expect(screen.getByText(/Source and decompilation never leave your PC/i)).toBeInTheDocument()
  })

  test('links directly to the versioned installer release', () => {
    render(<App />)
    expect(screen.getByRole('link', { name: /download for windows/i })).toHaveAttribute(
      'href',
      expect.stringContaining('/releases/download/v1.0.0/PZ-Modding-Workbench-Setup-1.0.0.exe'),
    )
  })
})
