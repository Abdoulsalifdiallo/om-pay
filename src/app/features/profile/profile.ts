import { Component, inject, signal } from '@angular/core';
import { Router, RouterLink } from '@angular/router';
import { AuthService } from '../../core/auth/auth.service';
import { ThemeService } from '../../core/services/theme.service';
import { I18nService, Lang } from '../../core/services/i18n.service';
import { SettingsService } from '../../core/services/settings.service';

@Component({
  selector: 'app-profile',
  imports: [RouterLink],
  templateUrl: './profile.html',
  styleUrl: './profile.scss',
})
export class Profile {
  private readonly router = inject(Router);
  private readonly auth = inject(AuthService);
  protected readonly theme = inject(ThemeService);
  protected readonly i18n = inject(I18nService);
  protected readonly settings = inject(SettingsService);

  protected readonly user = this.auth.currentUser;
  protected readonly showLogoutConfirm = signal(false);

  toggleDark(): void {
    this.theme.toggle();
  }

  toggleScanner(): void {
    this.settings.setScannerEnabled(!this.settings.scannerEnabled());
  }

  setLang(lang: Lang): void {
    this.i18n.setLang(lang);
  }

  askLogoutConfirmation(): void {
    this.showLogoutConfirm.set(true);
  }

  cancelLogout(): void {
    this.showLogoutConfirm.set(false);
  }

  confirmLogout(): void {
    this.auth.logout();
    this.router.navigateByUrl('/login');
  }
}
