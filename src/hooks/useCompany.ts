import { useAuth } from '../contexts/AuthContext';

export const useCompany = () => {
  const { profile } = useAuth();

  const getCompanyId = (): string | null => {
    return profile?.company_id || null;
  };

  const withCompanyId = <T extends Record<string, any>>(data: T): T & { company_id: string } => {
    const companyId = getCompanyId();
    if (!companyId) {
      throw new Error('Company ID non disponible');
    }
    return {
      ...data,
      company_id: companyId,
    };
  };

  return {
    companyId: getCompanyId(),
    withCompanyId,
  };
};
