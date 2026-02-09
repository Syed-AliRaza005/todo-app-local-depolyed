// This script clears authentication tokens to ensure first-time visitors see the landing page
// This is a temporary solution for development/testing purposes
if (typeof window !== 'undefined') {
  // Clear authentication tokens to ensure the landing page is shown
  localStorage.removeItem('auth_token');
  localStorage.removeItem('user_data');
  
  // Refresh the page to trigger the auth check again
  // setTimeout(() => window.location.reload(), 100);
}