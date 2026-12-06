'use client'

import { IChevronDown } from '@/components/ui/icons'
import type { SortMode } from '@/lib/catalog'

// ── CatalogTools ──────────────────────────────────────────────────────
// Sort order and a so'm price range, shown under the page title.
type Props = {
  sort: SortMode
  setSort: (s: SortMode) => void
  priceMin: string
  priceMax: string
  setPriceMin: (v: string) => void
  setPriceMax: (v: string) => void
  onReset: () => void
  active: boolean
}

const SORTS: { id: SortMode; label: string }[] = [
  { id: 'default', label: 'Tavsiya etilgan' },
  { id: 'cheap',   label: 'Avval arzonlari' },
  { id: 'dear',    label: 'Avval qimmatlari' },
  { id: 'name',    label: "Nomi bo'yicha (A–Z)" },
]

// Digits only, shown with spaces: "150000" → "150 000"
const onlyDigits = (v: string) => v.replace(/\D/g, '').slice(0, 10)
const spaced = (v: string) => v.replace(/\B(?=(\d{3})+(?!\d))/g, ' ')

export function CatalogTools({ sort, setSort, priceMin, priceMax, setPriceMin, setPriceMax, onReset, active }: Props) {
  return <div className="catalog-tools">
    <label className="ct-select-wrap">
      <select className="ct-select" aria-label="Saralash" value={sort} onChange={e => setSort(e.target.value as SortMode)}>
        {SORTS.map(s => <option key={s.id} value={s.id}>{s.label}</option>)}
      </select>
      <span className="ct-caret"><IChevronDown s={12}/></span>
    </label>
    <div className="ct-price">
      <span className="ct-price-label">Narx</span>
      <input inputMode="numeric" placeholder="dan" aria-label="Narx, dan (so'm)"
        value={spaced(priceMin)} onChange={e => setPriceMin(onlyDigits(e.target.value))}/>
      <span className="ct-dash">–</span>
      <input inputMode="numeric" placeholder="gacha" aria-label="Narx, gacha (so'm)"
        value={spaced(priceMax)} onChange={e => setPriceMax(onlyDigits(e.target.value))}/>
      <span className="ct-cur">{"so'm"}</span>
    </div>
    {active && <button className="ct-reset" onClick={onReset}>Tozalash</button>}
  </div>
}
