import React, { useState, useEffect } from 'react';
import './App.css';

function App() {
  const [healthStatus, setHealthStatus] = useState(null);
  const [testResponse, setTestResponse] = useState(null);
  const [userInfo, setUserInfo] = useState(null);
  const [userGroups, setUserGroups] = useState(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState(null);
  const [token, setToken] = useState(null);
  const [user, setUser] = useState(null);
  const [apiUrl, setApiUrl] = useState('http://localhost:5000');

  // Initialize: Get API URL from config and retrieve token from Easy Auth
  useEffect(() => {
    const initializeApp = async () => {
      // Get the API URL from runtime config (loaded from /config.js in index.html)
      if (window.ENV_CONFIG && window.ENV_CONFIG.REACT_APP_API_URL) {
        setApiUrl(window.ENV_CONFIG.REACT_APP_API_URL);
        console.log('API URL from config:', window.ENV_CONFIG.REACT_APP_API_URL);
      } else {
        console.warn('Config not loaded, using default API URL');
      }

      // Get token from Easy Auth /.auth/me endpoint
      try {
        const response = await fetch('/.auth/me', { credentials: 'include' });
        if (response.ok) {
          const auth = await response.json();
          if (auth && auth.length > 0) {
            setToken(auth[0].id_token);
            setUser(auth[0].user_id);
            console.log('Token retrieved from Easy Auth');
          }
        }
      } catch (err) {
        console.log('Easy Auth not available (local mode):', err);
      }
    };

    initializeApp();
  }, []);

  const callEndpoint = async (endpoint, setStateFunc) => {
    setLoading(true);
    setError(null);
    try {
      const headers = {
        'Content-Type': 'application/json',
      };
      
      // Add Bearer token if available
      if (token) {
        headers['Authorization'] = `Bearer ${token}`;
        console.log('Sending request with Bearer token');
      }

      // Make sure we use the full API URL and don't treat it as relative
      const fullUrl = new URL(endpoint, apiUrl).toString();
      console.log('Calling endpoint:', fullUrl);

      const response = await fetch(fullUrl, {
        credentials: 'include', // Important for Easy Auth cookies
        headers: headers,
      });
      
      if (!response.ok) {
        const errorText = await response.text();
        throw new Error(`HTTP error! status: ${response.status} - ${errorText}`);
      }
      
      const data = await response.json();
      setStateFunc(data);
    } catch (err) {
      setError(err.message);
      console.error('Error calling API:', err);
    } finally {
      setLoading(false);
    }
  };

  const checkHealth = () => callEndpoint('/api/health', setHealthStatus);
  const testBackend = () => callEndpoint('/api/test', setTestResponse);
  const getUserInfo = () => callEndpoint('/api/userinfo', setUserInfo);
  const getUserGroups = () => callEndpoint('/api/groups', setUserGroups);

  return (
    <div className="App">
      <header className="App-header admin-header">
        <h1>🔐 Admin Portal</h1>
        <p>Administrative Interface with Azure AD Authentication</p>
      </header>

      <main className="App-main">
        <div className="card">
          <h2>Authentication Status</h2>
          {user ? (
            <div className="response">
              <strong>✓ Authenticated</strong>
              <br />
              <strong>User:</strong> {user}
              <br />
              <strong>Token Available:</strong> {token ? 'Yes' : 'No'}
            </div>
          ) : (
            <div className="response">
              <strong>✗ Not Authenticated</strong>
              <br />
              <em>You will be automatically redirected to login by Easy Auth</em>
            </div>
          )}
        </div>

        <div className="card">
          <h2>1. Health Check</h2>
          <button onClick={checkHealth} disabled={loading}>
            Check Backend Health
          </button>
          {healthStatus && (
            <div className="response">
              <strong>Status:</strong> {healthStatus.status}
              <br />
              <strong>Message:</strong> {healthStatus.message}
            </div>
          )}
        </div>

        <div className="card">
          <h2>2. Test Endpoint</h2>
          <button onClick={testBackend} disabled={loading}>
            Call Test API
          </button>
          {testResponse && (
            <div className="response">
              <strong>Message:</strong> {testResponse.message}
              <br />
              <strong>Timestamp:</strong> {testResponse.timestamp}
            </div>
          )}
        </div>

        <div className="card">
          <h2>3. User Info from Backend</h2>
          <button onClick={getUserInfo} disabled={loading}>
            Get User Info
          </button>
          {userInfo && (
            <div className="response">
              <strong>Authenticated:</strong> {userInfo.authenticated ? 'Yes ✓' : 'No ✗'}
              <br />
              {userInfo.authenticated && (
                <div className="user-info">
                  <strong>User Name:</strong> {userInfo.user.name}
                  <br />
                  <strong>User ID:</strong> {userInfo.user.user_id}
                  <br />
                  <strong>Email:</strong> {userInfo.user.email || 'N/A'}
                  <br />
                  <strong>Username:</strong> {userInfo.user.username}
                  <br />
                  <strong>Roles:</strong> {userInfo.user.roles?.length > 0 ? userInfo.user.roles.join(', ') : 'None'}
                  <br />
                  <strong>Groups (Count):</strong> {userInfo.user.groups?.length || 0}
                </div>
              )}
              {!userInfo.authenticated && (
                <em>{userInfo.message}</em>
              )}
            </div>
          )}
        </div>

        <div className="card">
          <h2>4. User Groups (Authorization Debug)</h2>
          <button onClick={getUserGroups} disabled={loading}>
            Get My Groups
          </button>
          {userGroups && (
            <div className="response">
              <strong>User:</strong> {userGroups.user}
              <br />
              <strong>Authorized Group ID:</strong> 
              <br />
              <code style={{fontSize: '0.8em', wordBreak: 'break-all'}}>
                {userGroups.authorized_group_id || 'Not configured'}
              </code>
              <br />
              <br />
              <strong>Is Authorized:</strong> {userGroups.is_authorized ? '✅ Yes' : '❌ No'}
              <br />
              <br />
              <strong>My Groups ({userGroups.groups?.length || 0}):</strong>
              {userGroups.groups && userGroups.groups.length > 0 ? (
                <ul style={{textAlign: 'left', fontSize: '0.85em', maxHeight: '200px', overflowY: 'auto'}}>
                  {userGroups.groups.map((group, index) => (
                    <li key={index}>
                      <code style={{wordBreak: 'break-all'}}>
                        {group}
                        {group === userGroups.authorized_group_id && ' ✅ (Authorized)'}
                      </code>
                    </li>
                  ))}
                </ul>
              ) : (
                <div style={{marginTop: '10px'}}>
                  <em>No groups found in token</em>
                  <br />
                  <small>⚠️ Make sure "groups" claim is configured in Azure AD token configuration</small>
                </div>
              )}
            </div>
          )}
        </div>

        {loading && <div className="loading">Loading...</div>}
        {error && <div className="error">Error: {error}</div>}

        <div className="info">
          <h3>ℹ️ How Easy Auth Works (Both Frontend and Backend)</h3>
          <p>
            <strong>Flow:</strong>
          </p>
          <ol>
            <li>User visits frontend app</li>
            <li>Easy Auth redirects to Azure AD login if not authenticated</li>
            <li>User logs in with Azure AD credentials</li>
            <li>Easy Auth stores token and redirects back to app</li>
            <li>Frontend retrieves token from /.auth/me endpoint</li>
            <li>Frontend sends: <code>Authorization: Bearer &lt;token&gt;</code></li>
            <li>Backend's Easy Auth validates token</li>
            <li>If valid, injects user headers: <code>X-MS-CLIENT-PRINCIPAL-NAME</code>, etc.</li>
            <li>Your backend code receives authenticated request</li>
          </ol>
          <p>
            <strong>Note:</strong> Easy Auth is managed by Azure App Service at the platform level.
          </p>
          <p>
            <strong>Backend API URL:</strong> <code>{apiUrl}</code>
          </p>
        </div>
      </main>
    </div>
  );
}

export default App;
