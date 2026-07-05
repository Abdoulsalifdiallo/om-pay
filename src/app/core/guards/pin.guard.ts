import { inject } from '@angular/core';
import { CanActivateFn, Router } from '@angular/router';
import { AuthService } from '../auth/auth.service';

/** Guard fonctionnel protégeant /pin : redirige vers /login si aucune vérification n'est en cours. */
export const pinGuard: CanActivateFn = () => {
  const auth = inject(AuthService);
  const router = inject(Router);

  if (auth.pendingPhone() !== null) {
    return true;
  }
  return router.createUrlTree(['/login']);
};
