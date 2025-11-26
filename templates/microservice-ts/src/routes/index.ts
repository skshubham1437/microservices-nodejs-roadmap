import { Router, Request, Response } from 'express';

const router = Router();

// Import route modules
// import userRoutes from './userRoutes';

// Mount routes
// router.use('/users', userRoutes);

// Example route
router.get('/', (req: Request, res: Response) => {
  res.json({
    message: 'API is running',
    version: '1.0.0',
  });
});

export default router;

