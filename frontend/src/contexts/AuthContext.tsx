import { useState } from "react";
import { TOKEN_KEY, ROLE_CLAIM } from "../utils/constants";
import { useQueryClient } from "@tanstack/react-query";
import { AuthContext } from "../hooks/useAuth";

function parseToken(token: string | null): {
  email: string | null;
  roles: string[];
} {
  try {
    if (!token) return { email: null, roles: [] };
    const payload = JSON.parse(atob(token.split(".")[1]));
    const roles = payload?.[ROLE_CLAIM];
    return {
      email: payload.email ?? null,
      roles: Array.isArray(roles) ? roles : roles ? [roles] : [],
    };
  } catch {
    return { email: null, roles: [] };
  }
}

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const queryClient = useQueryClient();
  const [token, setToken] = useState<string | null>(() =>
    localStorage.getItem(TOKEN_KEY),
  );

  const { email, roles } = parseToken(token);
  const isAuthenticated = token !== null;

  const login = (newToken: string) => {
    queryClient.removeQueries();
    localStorage.setItem(TOKEN_KEY, newToken);
    setToken(newToken);
  };

  const logout = () => {
    queryClient.removeQueries();
    localStorage.removeItem(TOKEN_KEY);
    setToken(null);
  };

  const isAdmin = roles.includes("Admin");

  return (
    <AuthContext.Provider
      value={{ token, email, roles, isAdmin, isAuthenticated, login, logout }}
    >
      {children}
    </AuthContext.Provider>
  );
}
