'use client'

import { useEffect, useRef } from 'react'

/*
 * Lets the browser's (or phone's) Back button close a sheet — cart, checkout,
 * login, account, category drawer — instead of leaving the site.
 *
 * Each open sheet owns one history entry (same URL). Back pops the top sheet.
 * A sheet closed by its own ✕ gives its entry back with history.back(); that
 * is deferred one tick so a sheet opened in the same click (cart → checkout)
 * reuses the entry instead of racing the asynchronous back().
 */

type Entry = { close: () => void }
const stack: Entry[] = []
let skipPops = 0
let pendingBacks = 0
let timer: ReturnType<typeof setTimeout> | null = null
let listening = false

function onPop() {
  if (skipPops > 0) { skipPops--; return }
  stack.pop()?.close()
}

function flush() {
  timer = null
  if (pendingBacks <= 0) return
  const n = pendingBacks
  pendingBacks = 0
  skipPops++
  window.history.go(-n)
}

export function useBackClose(open: boolean, onClose: () => void) {
  const closeRef = useRef(onClose)
  useEffect(() => { closeRef.current = onClose })

  useEffect(() => {
    if (!open) return
    if (!listening) { window.addEventListener('popstate', onPop); listening = true }
    if (pendingBacks > 0) pendingBacks--          // reuse the entry a sheet just gave back
    else window.history.pushState({ luxSheet: true }, '')
    const entry: Entry = { close: () => closeRef.current() }
    stack.push(entry)
    return () => {
      const i = stack.indexOf(entry)
      if (i === -1) return                        // closed by Back: its entry is already gone
      stack.splice(i, 1)
      pendingBacks++
      if (!timer) timer = setTimeout(flush, 0)
    }
  }, [open])
}
