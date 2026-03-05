import { InsforgeMiddleware } from '@insforge/nextjs/middleware';

export default InsforgeMiddleware({
    baseUrl: process.env.NEXT_PUBLIC_INSFORGE_URL || 'https://yjqs6hkg.eu-central.insforge.app',
    publicRoutes: ['/', '/login', '/registro', '/recuperar', '/api/auth/callback'],
});

export const config = {
    matcher: [
        '/((?!api|_next/static|_next/image|favicon.ico|.*\\.(?:svg|png|jpg|jpeg|gif|webp)$).*)',
    ],
};
