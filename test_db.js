const { createClient } = require('@supabase/supabase-js');

const url = "https://yjqs6hkg.eu-central.insforge.app";
const key = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3OC0xMjM0LTU2NzgtOTBhYi1jZGVmMTIzNDU2NzgiLCJlbWFpbCI6ImFub25AaW5zZm9yZ2UuY29tIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzA5MTk2ODZ9.EBcMUrfULqtqSYlOagDxQVPtd552dx7mJk8KnQzDdyg";

const supabase = createClient(url, key);

async function test() {
    try {
        console.log("Checking DB status with Supabase Client...");

        // Check tables
        const cRes = await supabase.from('costaleros').select('id, nombre, email').limit(5);
        if (cRes.error) {
            console.error("Error fetching costaleros:", cRes.error.message);
        } else {
            console.log("Costaleros count:", cRes.data.length);
            console.log("Costaleros:", cRes.data);
        }
    } catch (e) {
        console.error("Exception:", e);
    }
}
test();
