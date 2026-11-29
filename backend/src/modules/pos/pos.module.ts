import { Module } from '@nestjs/common';
import {
  NegocioPanelController,
  PosController,
  RetirosCajaController,
  RetirosAdminController,
} from './pos.controller';
import { PosService } from './pos.service';
import { NegocioVentasService } from './negocio-ventas.service';
import { RetirosAdminService } from './retiros-admin.service';
import { SaldoModule } from '../saldo/saldo.module';
import { IdentidadModule } from '../identidad/identidad.module';

@Module({
  imports: [SaldoModule, IdentidadModule],
  controllers: [PosController, NegocioPanelController, RetirosAdminController, RetirosCajaController],
  providers: [PosService, NegocioVentasService, RetirosAdminService],
})
export class PosModule {}
