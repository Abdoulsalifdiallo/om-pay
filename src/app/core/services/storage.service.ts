import { Injectable } from '@angular/core';

/**
 * Fine wrapper around `localStorage` so the rest of the app never touches the
 * browser API directly (easier to swap/mock in tests, single point of JSON
 * (de)serialization and error handling).
 */
@Injectable({ providedIn: 'root' })
export class StorageService {
  private readonly prefix = 'om-pay:';

  get<T>(key: string): T | null {
    const raw = localStorage.getItem(this.prefix + key);
    if (raw === null) {
      return null;
    }
    try {
      return JSON.parse(raw) as T;
    } catch {
      return null;
    }
  }

  set<T>(key: string, value: T): void {
    localStorage.setItem(this.prefix + key, JSON.stringify(value));
  }

  remove(key: string): void {
    localStorage.removeItem(this.prefix + key);
  }
}
