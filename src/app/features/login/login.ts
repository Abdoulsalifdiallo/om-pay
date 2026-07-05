import { Component, OnDestroy, OnInit, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { PhoneInput } from '../../shared/phone-input/phone-input';
import { AuthService } from '../../core/auth/auth.service';
import { I18nService, Lang, TranslationKey } from '../../core/services/i18n.service';

const SENEGAL_PHONE_PATTERN = /^7[0-9]{8}$/;
const SMS_DELAY_MS = 600;
const CAROUSEL_INTERVAL_MS = 4000;

interface Slide {
  titleKey: TranslationKey;
  descKey: TranslationKey;
}

const SLIDES: Slide[] = [
  { titleKey: 'login.slide1.title', descKey: 'login.slide1.desc' },
  { titleKey: 'login.slide2.title', descKey: 'login.slide2.desc' },
  { titleKey: 'login.slide3.title', descKey: 'login.slide3.desc' },
];

@Component({
  selector: 'app-login',
  imports: [PhoneInput],
  templateUrl: './login.html',
  styleUrl: './login.scss',
})
export class Login implements OnInit, OnDestroy {
  private readonly router = inject(Router);
  private readonly auth = inject(AuthService);
  protected readonly i18n = inject(I18nService);

  protected readonly slides = SLIDES;
  protected readonly currentSlide = signal(0);
  protected readonly countryCode = signal('+221');
  protected readonly phone = signal('');
  protected readonly isSubmitting = signal(false);
  protected readonly errorMessage = signal<string | null>(null);
  protected readonly toastMessage = signal<string | null>(null);
  protected readonly year = new Date().getFullYear();

  private carouselTimer?: ReturnType<typeof setInterval>;

  ngOnInit(): void {
    this.carouselTimer = setInterval(() => {
      this.currentSlide.update((i) => (i + 1) % this.slides.length);
    }, CAROUSEL_INTERVAL_MS);
  }

  ngOnDestroy(): void {
    clearInterval(this.carouselTimer);
  }

  goToSlide(index: number): void {
    this.currentSlide.set(index);
  }

  setLang(lang: Lang): void {
    this.i18n.setLang(lang);
  }

  submit(): void {
    if (this.countryCode() !== '+221') {
      this.errorMessage.set(this.i18n.t('login.errorCountryUnsupported'));
      return;
    }

    const phone = this.phone();
    if (!SENEGAL_PHONE_PATTERN.test(phone)) {
      this.errorMessage.set(this.i18n.t('login.errorPhone'));
      return;
    }

    this.errorMessage.set(null);
    this.isSubmitting.set(true);
    this.auth.requestSmsCode(phone);
    this.toastMessage.set(this.i18n.t('login.smsSent'));

    setTimeout(() => {
      this.router.navigateByUrl('/pin');
    }, SMS_DELAY_MS);
  }
}
