import { useEffect, useState } from 'react'
import { checkConnection } from '../lib/supabase'
import { Database, AlertCircle, RefreshCw } from 'lucide-react'

const ConnectionValidator = ({ children }) => {
  const [status, setStatus] = useState('loading') // loading, success, error

  const verifyConnection = async () => {
    setStatus('loading')
    const isConnected = await checkConnection()
    if (isConnected) {
      setStatus('success')
    } else {
      setStatus('error')
    }
  }

  useEffect(() => {
    verifyConnection()
  }, [])

  if (status === 'loading') {
    return (
      <div className="flex h-screen w-screen flex-col items-center justify-center bg-gray-50 text-center">
        <div className="relative">
          <Database className="h-16 w-16 text-primary-200" />
          <div className="absolute inset-0 flex items-center justify-center">
            <RefreshCw className="h-8 w-8 animate-spin text-primary-600" />
          </div>
        </div>
        <h2 className="mt-6 text-xl font-semibold text-gray-900">Verifying Connection</h2>
        <p className="mt-2 text-gray-500">Checking your Supabase configuration...</p>
      </div>
    )
  }

  if (status === 'error') {
    return (
      <div className="flex h-screen w-screen flex-col items-center justify-center bg-gray-50 px-4 text-center">
        <div className="flex h-20 w-20 items-center justify-center rounded-full bg-red-100">
          <AlertCircle className="h-10 w-10 text-red-600" />
        </div>
        <h1 className="mt-6 text-2xl font-bold text-gray-900">Connection Failed</h1>
        <p className="mt-2 max-w-md text-gray-600">
          Unable to reach Supabase. Please check your `.env` file, ensure your project is active, and verify your network connection.
        </p>
        
        <div className="mt-8 space-y-4">
          <button
            onClick={verifyConnection}
            className="inline-flex items-center rounded-lg bg-primary-600 px-6 py-3 text-sm font-medium text-white shadow-sm hover:bg-primary-700"
          >
            <RefreshCw className="mr-2 h-4 w-4" />
            Try Again
          </button>
          
          <div className="block text-xs text-gray-400">
            Check the console for detailed error logs
          </div>
        </div>
      </div>
    )
  }

  return children
}

export default ConnectionValidator
