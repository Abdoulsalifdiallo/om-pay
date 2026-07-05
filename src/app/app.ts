import { Component, inject } from '@angular/core';
import { RouterOutlet } from '@angular/router';
import { ThemeService } from './core/services/theme.service';

@Component({
  selector: 'app-root',
  imports: [RouterOutlet],
  templateUrl: './app.html',
  styleUrl: './app.scss',
})
export class App {
  /** Injecté ici pour que l'effet de persistance/application du thème s'exécute dès le démarrage. */
  private readonly theme = inject(ThemeService);
}
