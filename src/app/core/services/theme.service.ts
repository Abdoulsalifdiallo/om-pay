import { Injectable, effect, inject, signal } from '@angular/core';
import { StorageService } from './storage.service';

export type ThemeMode = 'light' | 'dark';

const STORAGE_KEY = 'theme';

/** Thème clair/sombre exposé en signal, persisté et appliqué via un attribut sur <html>. */
@Injectable({ providedIn: 'root' })
export class ThemeService {
  private readonly storage = inject(StorageService);

  readonly mode = signal<ThemeMode>(this.storage.get<ThemeMode>(STORAGE_KEY) ?? 'light');

  constructor() {
    effect(() => {
      const mode = this.mode();
      document.documentElement.setAttribute('data-theme', mode);
      this.storage.set(STORAGE_KEY, mode);
    });
  }

  isDark(): boolean {
    return this.mode() === 'dark';
  }

  toggle(): void {
    this.mode.set(this.isDark() ? 'light' : 'dark');
  }

  setDark(isDark: boolean): void {
    this.mode.set(isDark ? 'dark' : 'light');
  }
}
