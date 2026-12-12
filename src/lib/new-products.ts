'use client'

import { createContext, useContext, useSyncExternalStore } from 'react'

/*
 * "New" badges depend on the clock. The page is rendered on the server, so
 * during hydration the browser uses the server's render time (no mismatch),
 * then the real time, re-checked once a minute so badges expire on their own.
 */
const MINUTE = 60_000
const subscribe = (cb: () => void) => { const t = setInterval(cb, MINUTE); return () => clearInterval(t) }
const currentMinute = () => Math.floor(Date.now() / MINUTE) * MINUTE

export const useNow = (serverNow: number) => useSyncExternalStore(subscribe, currentMinute, () => serverNow)

/** Ids of the products that are new right now (see isNewProduct). */
export const NewProductsContext = createContext<ReadonlySet<number>>(new Set())
export const useIsNewProduct = (id: number) => useContext(NewProductsContext).has(id)
