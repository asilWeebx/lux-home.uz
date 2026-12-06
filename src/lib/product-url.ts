'use client'

import { useSyncExternalStore } from 'react'

/*
 * The open product lives in the address bar as `?p=<id>`, so a product can be
 * shared as a link and the browser's (or phone's) Back button closes it instead
 * of leaving the site. Opening from the catalog adds one history entry;
 * switching to a similar product replaces it, so Back always returns to the
 * catalog in one step.
 */

const PARAM = 'p'
const listeners = new Set<() => void>()
const notify = () => listeners.forEach(l => l())

function read(): number | null {
  const raw = new URLSearchParams(window.location.search).get(PARAM)
  const id = Number(raw)
  return raw && Number.isInteger(id) && id > 0 ? id : null
}

function subscribe(listener: () => void) {
  listeners.add(listener)
  window.addEventListener('popstate', listener)
  return () => { listeners.delete(listener); window.removeEventListener('popstate', listener) }
}

/** The product id in the URL; null on the server and before hydration. */
export const useOpenProductId = () => useSyncExternalStore(subscribe, read, () => null)

function urlFor(id: number | null) {
  const url = new URL(window.location.href)
  if (id == null) url.searchParams.delete(PARAM)
  else url.searchParams.set(PARAM, String(id))
  return url.pathname + url.search + url.hash
}

export function openProduct(id: number) {
  const current = read()
  if (current === id) return
  if (current != null) window.history.replaceState(window.history.state, '', urlFor(id))
  else window.history.pushState({ luxProduct: true }, '', urlFor(id))
  notify()
}

export function closeProduct() {
  if (read() == null) return
  // Opened here: step back to the catalog entry. Arrived by a shared link:
  // there is no catalog entry behind it, so just clean the URL.
  if (window.history.state?.luxProduct) window.history.back()
  else { window.history.replaceState(window.history.state, '', urlFor(null)); notify() }
}

/** Link to share for a product. */
export const productLink = (id: number) => window.location.origin + '/?' + PARAM + '=' + id
