import React, { useState } from 'react';
import { useAuth } from '../contexts/AuthContext';
import { LogIn, Package, UserPlus, Mail } from 'lucide-react';

export const Login: React.FC = () => {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [nomComplet, setNomComplet] = useState('');
  const [nomEntreprise, setNomEntreprise] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');
  const [isSignUp, setIsSignUp] = useState(false);
  const [isForgotPassword, setIsForgotPassword] = useState(false);
  const { signIn, signUp, resetPassword } = useAuth();

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    setSuccess('');
    setLoading(true);

    if (isForgotPassword) {
      const { error } = await resetPassword(email);
      if (error) {
        setError('Erreur lors de l\'envoi de l\'email. Vérifiez votre adresse.');
      } else {
        setSuccess('Un email de réinitialisation a été envoyé à votre adresse.');
        setEmail('');
      }
    } else if (isSignUp) {
      if (!nomComplet.trim()) {
        setError('Veuillez entrer votre nom complet');
        setLoading(false);
        return;
      }
      if (!nomEntreprise.trim()) {
        setError('Veuillez entrer le nom de votre entreprise');
        setLoading(false);
        return;
      }
      const { error } = await signUp(email, password, nomComplet, nomEntreprise);
      if (error) {
        setError('Erreur lors de l\'inscription. Vérifiez vos informations.');
      } else {
        setSuccess('Inscription réussie ! Vous pouvez maintenant vous connecter.');
        setIsSignUp(false);
        setNomComplet('');
        setNomEntreprise('');
        setEmail('');
        setPassword('');
      }
    } else {
      const { error } = await signIn(email, password);
      if (error) {
        setError('Email ou mot de passe incorrect');
      }
    }

    setLoading(false);
  };

  return (
    <div className="min-h-screen bg-gradient-to-br from-blue-50 via-blue-100 to-blue-50 flex items-center justify-center p-3 sm:p-4">
      <div className="bg-white rounded-xl sm:rounded-2xl shadow-xl w-full max-w-md p-6 sm:p-8">
        <div className="text-center mb-6 sm:mb-8">
          <div className="inline-flex items-center justify-center w-14 h-14 sm:w-16 sm:h-16 bg-gradient-to-br from-blue-500 to-blue-600 rounded-xl sm:rounded-2xl mb-3 sm:mb-4 shadow-lg">
            <Package className="w-7 h-7 sm:w-8 sm:h-8 text-white" />
          </div>
          <h1 className="text-2xl sm:text-3xl font-bold text-gray-900 mb-2">Gestion Stock Pro</h1>
          <p className="text-sm sm:text-base text-gray-600">
            {isForgotPassword ? 'Réinitialiser votre mot de passe' : isSignUp ? 'Créez votre compte' : 'Connectez-vous à votre compte'}
          </p>
        </div>

        <form onSubmit={handleSubmit} className="space-y-4 sm:space-y-6">
          {error && (
            <div className="bg-red-50 border border-red-200 text-red-700 px-3 sm:px-4 py-2.5 sm:py-3 rounded-lg text-xs sm:text-sm">
              {error}
            </div>
          )}

          {success && (
            <div className="bg-green-50 border border-green-200 text-green-700 px-3 sm:px-4 py-2.5 sm:py-3 rounded-lg text-xs sm:text-sm">
              {success}
            </div>
          )}

          {isSignUp && !isForgotPassword && (
            <>
              <div>
                <label htmlFor="nomComplet" className="block text-xs sm:text-sm font-medium text-gray-700 mb-1.5 sm:mb-2">
                  Nom complet
                </label>
                <input
                  id="nomComplet"
                  type="text"
                  value={nomComplet}
                  onChange={(e) => setNomComplet(e.target.value)}
                  required
                  className="w-full px-3 sm:px-4 py-2.5 sm:py-3 text-sm sm:text-base border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent transition"
                  placeholder="Jean Dupont"
                />
              </div>
              <div>
                <label htmlFor="nomEntreprise" className="block text-xs sm:text-sm font-medium text-gray-700 mb-1.5 sm:mb-2">
                  Nom de votre entreprise
                </label>
                <input
                  id="nomEntreprise"
                  type="text"
                  value={nomEntreprise}
                  onChange={(e) => setNomEntreprise(e.target.value)}
                  required
                  className="w-full px-3 sm:px-4 py-2.5 sm:py-3 text-sm sm:text-base border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent transition"
                  placeholder="Ma Boutique SARL"
                />
              </div>
            </>
          )}

          <div>
            <label htmlFor="email" className="block text-xs sm:text-sm font-medium text-gray-700 mb-1.5 sm:mb-2">
              Email
            </label>
            <input
              id="email"
              type="email"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              required
              className="w-full px-3 sm:px-4 py-2.5 sm:py-3 text-sm sm:text-base border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent transition"
              placeholder="votre@email.com"
            />
          </div>

          {!isForgotPassword && (
            <div>
              <label htmlFor="password" className="block text-xs sm:text-sm font-medium text-gray-700 mb-1.5 sm:mb-2">
                Mot de passe
              </label>
              <input
                id="password"
                type="password"
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                required
                minLength={6}
                className="w-full px-3 sm:px-4 py-2.5 sm:py-3 text-sm sm:text-base border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent transition"
                placeholder="••••••••"
              />
            </div>
          )}

          <button
            type="submit"
            disabled={loading}
            className="w-full bg-gradient-to-r from-blue-500 to-blue-600 hover:from-blue-600 hover:to-blue-700 active:from-blue-700 active:to-blue-800 text-white font-medium py-2.5 sm:py-3 px-4 rounded-lg transition-all flex items-center justify-center gap-2 disabled:opacity-50 disabled:cursor-not-allowed shadow-md hover:shadow-lg"
          >
            {isForgotPassword ? <Mail className="w-4 h-4 sm:w-5 sm:h-5" /> : isSignUp ? <UserPlus className="w-4 h-4 sm:w-5 sm:h-5" /> : <LogIn className="w-4 h-4 sm:w-5 sm:h-5" />}
            <span className="text-sm sm:text-base">
              {loading ? (isForgotPassword ? 'Envoi...' : isSignUp ? 'Inscription...' : 'Connexion...') : (isForgotPassword ? 'Envoyer le lien' : isSignUp ? 'S\'inscrire' : 'Se connecter')}
            </span>
          </button>
        </form>

        <div className="mt-5 sm:mt-6 text-center space-y-3">
          {!isForgotPassword && (
            <button
              type="button"
              onClick={() => {
                setIsSignUp(!isSignUp);
                setError('');
                setSuccess('');
              }}
              className="block w-full text-xs sm:text-sm text-blue-600 hover:text-blue-700 active:text-blue-800 font-medium transition"
            >
              {isSignUp ? 'Déjà un compte ? Se connecter' : 'Pas encore de compte ? S\'inscrire'}
            </button>
          )}

          {!isSignUp && (
            <button
              type="button"
              onClick={() => {
                setIsForgotPassword(!isForgotPassword);
                setError('');
                setSuccess('');
              }}
              className="block w-full text-xs sm:text-sm text-gray-600 hover:text-gray-700 active:text-gray-800 font-medium transition"
            >
              {isForgotPassword ? 'Retour à la connexion' : 'Mot de passe oublié ?'}
            </button>
          )}
        </div>

        {isSignUp && !isForgotPassword && (
          <div className="mt-4 p-3 bg-blue-50 rounded-lg">
            <p className="text-xs sm:text-sm text-gray-700 leading-relaxed">
              <span className="font-semibold">Note :</span> En vous inscrivant, vous devenez l'administrateur principal de votre entreprise.
              Vous pourrez ensuite créer des comptes pour vos gestionnaires dans l'application.
            </p>
          </div>
        )}
      </div>
    </div>
  );
};
