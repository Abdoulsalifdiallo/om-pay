import { Injectable, inject, signal } from '@angular/core';
import { StorageService } from './storage.service';

const STORAGE_KEY = 'scannerEnabled';

/** Réglage "Scanner" (Profil), persisté et lu par l'écran d'accueil. */
@Injectable({ providedIn: 'root' })
export class SettingsService {
  private readonly storage = inject(StorageService);

  readonly scannerEnabled = signal<boolean>(this.storage.get<boolean>(STORAGE_KEY) ?? false);

  setScannerEnabled(enabled: boolean): void {
    this.scannerEnabled.set(enabled);
    this.storage.set(STORAGE_KEY, enabled);
  }
}
