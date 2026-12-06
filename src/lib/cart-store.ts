'use client'

import { isWeightUnit } from './format'
import { createPersistentStore } from './persistent-store'
import type { CartItem, Product } from './types'

/*
 * The cart, kept in localStorage so it survives a reload or a later visit.
 * What was saved may be days old, so the storefront re-checks it against the
 * live catalog (reconcileCart) before showing it: prices, stock and items
 * that have gone away.
 */

/** Cap used for items without stock tracking; Infinity can't be saved as JSON. */
export const NO_STOCK_LIMIT = 9999

const isLine = (x: unknown): x is CartItem => {
  const it = x as CartItem
  return !!it && typeof it.key === 'string' && typeof it.product_id === 'number'
    && typeof it.qty === 'number' && Number.isFinite(it.qty) && it.qty > 0
}

const sanitize = (saved: unknown): CartItem[] => Array.isArray(saved) ? saved.filter(isLine) : []

export const cartStore = createPersistentStore<CartItem[]>('lux_cart', [], sanitize)

const round3 = (n: number) => Math.round(n * 1000) / 1000

/** Refreshes each saved line from the catalog; returns the same array when nothing changed. */
export function reconcileCart(items: CartItem[], products: Product[]): CartItem[] {
  if (!items.length || !products.length) return items
  const byId = new Map(products.map(p => [p.id, p]))
  let changed = false
  const next: CartItem[] = []

  for (const it of items) {
    const p = byId.get(it.product_id)
    let fresh: CartItem | null = null

    if (p && it.variant_id) {
      const v = p.variants?.find(x => x.id === it.variant_id)
      if (v && v.in_stock) {
        const max = v.stock != null ? Math.floor(v.stock) : NO_STOCK_LIMIT
        if (max > 0) fresh = { ...it, name: p.name, image: p.image, variant_name: v.name, price: v.price,
          currency: v.currency || '', cur_price: v.cur_price, maxQty: max, qty: Math.min(it.qty, max) }
      }
    } else if (p) {
      const u = p.units?.find(x => (x.unit_id ?? null) === (it.unit_id ?? null))
      if (u) {
        const weight = isWeightUnit(u.unit_name)
        const mult = u.multiplier || 1
        const max = p.stock_type === 'tracked'
          ? (weight ? round3(p.stock / mult) : Math.floor(p.stock / mult))
          : NO_STOCK_LIMIT
        if (max > 0) fresh = { ...it, name: p.name, image: p.image, unit_name: u.unit_name || 'dona', weight,
          price: u.price, currency: u.currency || '', cur_price: u.cur_price, maxQty: max, qty: Math.min(it.qty, max) }
      }
    }

    if (!fresh) { changed = true; continue }
    if (!changed && (Object.keys(fresh) as (keyof CartItem)[]).some(k => fresh[k] !== it[k])) changed = true
    next.push(fresh)
  }
  return changed ? next : items
}
