const { randomUUID } = require('node:crypto');
const { NestFactory } = require('../../../backend/node_modules/@nestjs/core');
const { AppModule } = require('../../../backend/dist/app.module');
const { configureApp } = require('../../../backend/dist/app.setup');
const { StorageService } = require('../../../backend/dist/common/storage/storage.service');

async function arrancar() {
  const app = await NestFactory.create(AppModule);
  configureApp(app);

  const storage = app.get(StorageService);
  storage.upload = async (file, folder) => {
    const publicId = `pruebas/${folder}/${randomUUID()}`;
    return {
      url: `https://example.invalid/${publicId}`,
      publicId,
      nombre: file.originalname,
    };
  };
  storage.remove = async () => undefined;

  await app.listen(Number(process.env.PORT || 3000), '127.0.0.1');
}

arrancar().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
