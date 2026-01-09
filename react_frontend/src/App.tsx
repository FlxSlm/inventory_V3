import { useState } from 'react'
import './App.css'

function App() {
  const [count, setCount] = useState(0)

  return (
    <>
      <div>
        <h1>Inventory Project Frontend</h1>
        <p>Connected to Laravel Backend at http://localhost:8000</p>
      </div>
    </>
  )
}

export default App