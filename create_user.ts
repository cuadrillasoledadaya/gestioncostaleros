import { insforge } from './src/lib/insforge';

async function createSuperUser() {
    console.log("Creating new user...");
    const email = 'proyectoszipi@gmail.com';
    const password = 'Chiqui';

    try {
        // 1. Sign up user
        const { data: authData, error: authError } = await insforge.auth.signUp({
            email,
            password
        });

        if (authError) {
            console.error("Error creating user:", authError.message);
            // Si el usuario ya existe, podríamos intentar hacer login para obtener el ID,
            // pero si existe quizás sign-up falle con 'User already exists'.
            return;
        }

        console.log("User created or checked successfully. Auth Data:", authData);
        let userId = authData?.user?.id;

        if (!userId) {
            // Attempt to sign in to get the user ID if sign up says already found but doesn't return full ID
            // or if it returns empty data when requiring email confirmation (though usually it returns user obj).
            const { data: loginData, error: loginError } = await insforge.auth.signInWithPassword({
                email,
                password
            });
            if (loginError) {
                console.error("Login after signup failed:", loginError.message);
                return;
            }
            userId = loginData?.user?.id;
        }

        if (!userId) {
            console.error("Could not obtain user ID from auth.");
            return;
        }

        console.log("User ID is:", userId);

        // 2. Check if user exists in costaleros
        const { data: costaleroData, error: searchError } = await insforge.database.from('costaleros')
            .select('id')
            .eq('email', email)
            .single();

        if (costaleroData) {
            console.log("Costalero record exists, updating role and user_id...");
            // Update existing
            const { error: updateError } = await insforge.database.from('costaleros')
                .update({ rol: 'superadmin', user_id: userId })
                .eq('id', costaleroData.id);

            if (updateError) {
                console.error("Error updating costalero:", updateError.message);
            } else {
                console.log("Successfully updated existing costalero to superadmin.");
            }
        } else {
            console.log("Costalero record does not exist, inserting new one...");
            const { error: insertError } = await insforge.database.from('costaleros')
                .insert([{
                    nombre: 'Super',
                    apellidos: 'Admin',
                    email: email,
                    rol: 'superadmin',
                    user_id: userId
                }]);
            if (insertError) {
                console.error("Error inserting new costalero:", insertError.message);
            } else {
                console.log("Successfully created new superadmin costalero.");
            }
        }

    } catch (e) {
        console.error("Exception in script:", e);
    }
}

createSuperUser();
