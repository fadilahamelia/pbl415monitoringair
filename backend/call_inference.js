const { predictReading } = require('./src/services/python_inference_client');

async function main() {
  try {
    const result = await predictReading({
      turbidity: 12.0,
      ph: 7.0,
      tds: 420.0,
      temperature: 27.0,
    });

    console.log(JSON.stringify(result, null, 2));
  } catch (error) {
    console.error('Inference call failed:');
    console.error(error);
    process.exitCode = 1;
  }
}

main();
