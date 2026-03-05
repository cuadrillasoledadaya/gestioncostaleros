import { useEffect, useState } from 'react';
import { supabase } from '@/lib/supabase';
import { checkIsMaster } from '@/app/actions';
import { useUser, useAuth } from '@insforge/nextjs';

export function useUserRole() {
    const { user: authUser, isLoaded: userLoaded } = useUser();
    const { isSignedIn, isLoaded: authLoaded } = useAuth();

    const [isCostalero, setIsCostalero] = useState<boolean | null>(null);
    const [isAdmin, setIsAdmin] = useState<boolean | null>(null);
    const [isMaster, setIsMaster] = useState<boolean | null>(null);
    const [rol, setRol] = useState<string | null>(null);
    const [loading, setLoading] = useState(true);
    const [userId, setUserId] = useState<string | null>(null);
    const [costaleroId, setCostaleroId] = useState<string | null>(null);

    // Permission flags
    const [canManageEvents, setCanManageEvents] = useState(false);
    const [canManageAnnouncements, setCanManageAnnouncements] = useState(false);
    const [canManageSeasons, setCanManageSeasons] = useState(false);
    const [canManageRoles, setCanManageRoles] = useState(false);

    useEffect(() => {
        // Wait for auth to load
        if (!userLoaded || !authLoaded) return;

        let mounted = true;

        const checkRole = async () => {
            // If not signed in, reset everything
            if (!isSignedIn || !authUser) {
                if (mounted) {
                    setIsCostalero(false);
                    setIsAdmin(false);
                    setIsMaster(false);
                    setRol(null);
                    setUserId(null);
                    setCostaleroId(null);
                    setCanManageEvents(false);
                    setCanManageAnnouncements(false);
                    setCanManageSeasons(false);
                    setCanManageRoles(false);
                    setLoading(false);
                }
                return;
            }

            try {
                if (!mounted) return;
                setUserId(authUser.id);

                // 1. Identify by Master Email (SUPERADMIN)
                const email = authUser.email;
                let isMasterEmail = false;

                if (email?.trim().toLowerCase() === 'proyectoszipi@gmail.com') {
                    isMasterEmail = true;
                } else if (email) {
                    try {
                        isMasterEmail = await checkIsMaster(email);
                    } catch (e) {
                        console.warn("checkIsMaster failed, ignoring:", e);
                    }
                }

                if (mounted) setIsMaster(isMasterEmail);

                // 2. Fetch from costaleros table
                const { data: costaleroData, error } = await supabase
                    .from('costaleros')
                    .select('id, rol')
                    .eq('user_id', authUser.id)
                    .single();

                if (!mounted) return;

                let currentRol = 'costalero';

                if (costaleroData) {
                    setIsCostalero(true);
                    setCostaleroId(costaleroData.id);
                    currentRol = costaleroData.rol || 'costalero';

                    if (isMasterEmail) {
                        currentRol = 'superadmin';
                    }

                    setRol(currentRol);
                } else {
                    // Even if not in costaleros table, if they are master email, they are superadmin
                    if (isMasterEmail) {
                        setIsCostalero(false); // Maybe not a costalero, but still an admin
                        setRol('superadmin');
                    } else {
                        setIsCostalero(false);
                        setRol(null);
                    }
                }

                // 3. Determine permissions
                const effectiveRol = (isMasterEmail || currentRol === 'superadmin') ? 'superadmin' : currentRol;
                const isEffectiveAdmin = effectiveRol === 'superadmin' || effectiveRol === 'capataz' || effectiveRol === 'auxiliar';

                if (mounted) {
                    setIsAdmin(isEffectiveAdmin);
                    setCanManageEvents(isEffectiveAdmin);
                    setCanManageAnnouncements(isEffectiveAdmin);
                    setCanManageSeasons(isMasterEmail || effectiveRol === 'superadmin');
                    setCanManageRoles(isMasterEmail || effectiveRol === 'superadmin');
                    setLoading(false);
                }

            } catch (error) {
                console.error("Error checking role:", error);
                if (mounted) {
                    setIsAdmin(false);
                    setLoading(false);
                }
            }
        };

        checkRole();

        return () => {
            mounted = false;
        };
    }, [authUser, isSignedIn, userLoaded, authLoaded]);

    return {
        isCostalero,
        isAdmin,
        isMaster,
        rol,
        loading,
        userId,
        costaleroId,
        canManageEvents,
        canManageAnnouncements,
        canManageSeasons,
        canManageRoles
    };
}
