import { Module } from '@nestjs/common';
import { SettingsExtrasController } from './settings-extras.controller';

@Module({ controllers: [SettingsExtrasController] })
export class SettingsExtrasModule {}
