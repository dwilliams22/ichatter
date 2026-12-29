import { connect, Error } from 'mongoose'

export async function connectDB() {
  try {
    const mongoURI = process.env.MONGO_URI

    if (!mongoURI) {
      throw new Error('MONGO_URI is required')
    }

    const dbConnection = await connect(mongoURI)
    console.log('MongoDB connected', dbConnection.connection.host)
  } catch (error: unknown) {
    if (error instanceof Error.MongooseServerSelectionError) {
      console.error('Could not reach MongoDB server:', error.message)
    } else {
      console.log('MongoDB connection error:', error)
    }

    process.exit(1)
  }
}
