import { useEffect, useState } from 'react'
import { Link } from 'react-router-dom'
import { getMisSaldos } from '../../api/recargas.api'
import { Section } from '../../components/form/Field'
import { Skeleton } from '../../components/ui/Skeleton'
import { formatBs, formatDay, getErrorMessage } from '../../utils/format'
import { MOMENTO_EVENTO, plazoTexto } from '../../utils/movimientos'

/**
 * HU-052 (cliente): saldo de la billetera dentro de "Mi perfil". La billetera es única, pero el
 * saldo se lleva por evento, así que se muestra el total y el detalle de cada evento.
 */
export default function SaldoPerfilSection() {
  const [saldos, setSaldos] = useState(null)
  const [error, setError] = useState('')

  useEffect(() => {
    let cancel = false
    getMisSaldos()
      .then(({ data }) => !cancel && setSaldos(Array.isArray(data?.saldos) ? data.saldos : []))
      .catch((err) => !cancel && setError(getErrorMessage(err, 'No se pudo cargar tu saldo.')))
    return () => {
      cancel = true
    }
  }, [])

  const conSaldo = (saldos ?? []).filter((s) => Number(s.saldo) > 0)
  const total = conSaldo.reduce((acc, s) => acc + Number(s.saldo), 0)

  return (
    <Section title="Mi billetera">
      {error && <p className="text-sm text-danger" role="alert">{error}</p>}
      {!saldos && !error && (
        <div className="space-y-2" aria-busy="true">
          <span className="sr-only">Cargando saldo…</span>
          <Skeleton className="h-8 w-32" />
          <Skeleton className="h-4 w-2/3" />
        </div>
      )}
      {saldos && (
        <div className="space-y-4">
          <div className="flex flex-wrap items-end justify-between gap-3">
            <div>
              <p className="text-[11px] font-semibold uppercase tracking-wide text-muted">Saldo total</p>
              <p className="font-display text-3xl font-bold tabular-nums text-ink">{formatBs(total)}</p>
              <p className="text-xs text-muted">
                {conSaldo.length
                  ? `En ${conSaldo.length} ${conSaldo.length === 1 ? 'evento' : 'eventos'}. Cada saldo se usa solo en su evento.`
                  : 'No tienes saldo en ningún evento.'}
              </p>
            </div>
            <div className="flex flex-wrap gap-2">
              <Link to="/mi-manilla" className="btn-secondary btn-sm">
                Ver mi manilla
              </Link>
              <Link to="/mi-manilla/movimientos" className="btn-secondary btn-sm">
                Ver movimientos
              </Link>
            </div>
          </div>
          {conSaldo.length > 0 && (
            <ul className="divide-y divide-border rounded-lg border border-border">
              {conSaldo.map((s) => (
                <li key={s.eventoId} className="flex flex-wrap items-center justify-between gap-2 px-3 py-2.5 text-sm">
                  <div className="min-w-0">
                    <p className="truncate font-medium text-ink">{s.titulo}</p>
                    <p className="text-xs text-muted">
                      {s.momento === 'FINALIZADO'
                        ? plazoTexto(s.plazoRetiro, formatDay)
                        : MOMENTO_EVENTO[s.momento]?.label ?? 'Saldo del evento'}
                    </p>
                  </div>
                  <span className="shrink-0 font-semibold tabular-nums text-success">{formatBs(s.saldo)}</span>
                </li>
              ))}
            </ul>
          )}
        </div>
      )}
    </Section>
  )
}
