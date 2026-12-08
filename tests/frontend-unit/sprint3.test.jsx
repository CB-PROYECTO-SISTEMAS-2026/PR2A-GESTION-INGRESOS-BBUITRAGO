import { render, screen, waitFor } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import { MemoryRouter, Route, Routes } from 'react-router-dom'
import { beforeEach, expect, it, vi } from 'vitest'
import api from '../../frontend/src/api/axios'
import Reportes from '../../frontend/src/modules/sprint3/Reportes'
import HistorialAccesos from '../../frontend/src/modules/sprint3/HistorialAccesos'
import Reembolsos from '../../frontend/src/modules/sprint3/Reembolsos'
import { Comprobante, HistorialDevoluciones } from '../../frontend/src/modules/sprint3/Devoluciones'

vi.mock('../../frontend/src/api/axios', () => ({ default: { get: vi.fn(), post: vi.fn(), patch: vi.fn() } }))
beforeEach(() => vi.resetAllMocks())

it('conserva la clave cuando el organizador reintenta una incidencia del mismo evento', async () => {
  const user = userEvent.setup()
  api.get.mockImplementation(async (url) => ({
    data: url.includes('/incidencias')
      ? []
      : {
          evento: { titulo: 'Festival' },
          cantidadEventos: 1,
          entradas: { bruto: 40, ingresoNeto: 35, reembolsos: 5, compras: 1 },
          negocios: { total: 8, ventas: 1 },
          accesos: {},
          movimientos: [],
          saldos: [],
          operadores: [],
        },
  }))
  api.post.mockRejectedValueOnce(new Error('Conexión interrumpida')).mockResolvedValue({})
  render(
    <MemoryRouter initialEntries={['/evento/e1']}>
      <Routes>
        <Route path="/evento/:id" element={<Reportes />} />
      </Routes>
    </MemoryRouter>,
  )
  await user.type(await screen.findByLabelText('Qué ocurrió y dónde'), 'Puerta cerrada')
  await user.click(screen.getByRole('button', { name: 'Enviar al administrador' }))
  await screen.findByRole('alert')
  await user.click(screen.getByRole('button', { name: 'Enviar al administrador' }))
  expect(api.post.mock.calls[1]).toEqual(api.post.mock.calls[0])
  expect(api.post.mock.calls[0][0]).toBe('/reportes/evento/e1/incidencias')
})

it('muestra los rankings separados, con posiciones, y los de clientes solo si llegan', async () => {
  const fila = (nombre, tipo) => ({ operadorId: nombre, nombre, tipo, cantidad: 1, total: 10 })
  const datos = {
    cantidadEventos: 1,
    entradas: { bruto: 0, ingresoNeto: 0, reembolsos: 0, compras: 0 },
    negocios: { total: 0, ventas: 0 },
    accesos: {},
    movimientos: [],
    saldos: [],
    operadores: [fila('Rosa', 'RECARGA'), fila('Dario', 'DEVOLUCION'), fila('Raul', 'RECARGA')],
  }
  const clientes = { recargas: [{ usuarioId: 'c1', nombre: 'Carla', cantidad: 2, total: 50 }], devoluciones: [] }
  const filasDe = (titulo) =>
    [...screen.getByRole('heading', { name: titulo }).parentElement.querySelectorAll('tbody tr')].map((tr) =>
      [...tr.cells].slice(0, 2).map((td) => td.textContent),
    )

  api.get.mockResolvedValue({ data: { ...datos, clientes } })
  const admin = render(
    <MemoryRouter>
      <Reportes admin />
    </MemoryRouter>,
  )
  await screen.findByRole('heading', { name: 'Clientes que más recargan' })
  expect(filasDe('Clientes que más recargan')).toEqual([['1', 'Carla']])
  expect(filasDe('Recargadores')).toEqual([['1', 'Rosa'], ['2', 'Raul']])
  expect(filasDe('Encargados de devoluciones')).toEqual([['1', 'Dario']])
  admin.unmount()

  api.get.mockResolvedValue({ data: datos })
  render(
    <MemoryRouter>
      <Reportes />
    </MemoryRouter>,
  )
  await screen.findByRole('heading', { name: 'Recargadores' })
  expect(screen.queryByRole('heading', { name: /^Clientes/ })).toBeNull()
})

it('solicita devolución de la entrada elegida y vuelve al historial', async () => {
  api.get.mockResolvedValue({ data: [] })
  api.post.mockResolvedValue({})
  const user = userEvent.setup()
  render(
    <MemoryRouter initialEntries={['/mis-reembolsos?entrada=t1']}>
      <Reembolsos />
    </MemoryRouter>,
  )
  await user.type(screen.getByLabelText('Motivo de la devolución'), 'Cambio de fecha')
  await user.click(screen.getByText('Solicitar reembolso'))
  await screen.findByText(/Solicitud registrada/)
  expect(api.post).toHaveBeenCalledWith('/entradas/t1/reembolso', { motivo: 'Cambio de fecha' })
  expect(screen.queryByLabelText('Motivo de la devolución')).toBeNull()
})

it('sube una foto vinculada a la transacción confirmada', async () => {
  api.post.mockResolvedValue({})
  const user = userEvent.setup()
  render(<Comprobante id="t1" />)
  await user.upload(
    screen.getByLabelText(/Foto del comprobante/),
    new File(['foto'], 'foto.png', { type: 'image/png' }),
  )
  await user.click(screen.getByText('Guardar comprobante'))
  await screen.findByText('Comprobante guardado.')
  expect(api.post.mock.calls[0][0]).toBe('/devoluciones/t1/comprobante')
  expect(api.post.mock.calls[0][1].get('foto').name).toBe('foto.png')
})

it('pagina las devoluciones del encargado dentro del evento seleccionado', async () => {
  api.get.mockImplementation(async (url) => ({
    data: url.endsWith('/contexto')
      ? { eventos: [{ id: 'e1', titulo: 'Festival' }] }
      : { devoluciones: [], cantidad: 51, pageSize: 50 },
  }))
  const user = userEvent.setup()
  render(<HistorialDevoluciones />)
  await user.click(await screen.findByText('Siguiente'))
  await waitFor(() =>
    expect(api.get).toHaveBeenCalledWith('/historiales/devoluciones?eventoId=e1&page=2'),
  )
})

it('permite consultar registros anteriores al límite y vuelve a la primera página al cambiar de fecha', async () => {
  const fechas = [{ id: 'd1', fecha: '2026-11-15' }, { id: 'd2', fecha: '2026-11-16' }]
  api.get.mockImplementation(async (url) => ({
    data: url.endsWith('mis-eventos')
      ? { eventos: [{ id: 'e1', titulo: 'Feria', fechas }] }
      : { fechaId: 'd1', pageSize: 200, registros: [], total: 201 },
  }))
  const user = userEvent.setup()
  render(<MemoryRouter><HistorialAccesos /></MemoryRouter>)
  await user.click(await screen.findByRole('button', { name: 'Siguiente' }))
  await waitFor(() => expect(api.get).toHaveBeenCalledWith('/acceso/eventos/e1/registros?page=2'))
  await user.selectOptions(screen.getByRole('combobox', { name: 'Fecha' }), 'd2')
  await waitFor(() => expect(api.get).toHaveBeenCalledWith('/acceso/eventos/e1/registros?fechaId=d2&page=1'))
})
