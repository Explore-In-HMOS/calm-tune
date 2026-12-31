import { image } from '@kit.ImageKit';
import { effectKit } from '@kit.ArkGraphics2D';

export async function ImageBlur(imageBuffer: ArrayBuffer): Promise<image.PixelMap> {
  const imageSource: image.ImageSource = image.createImageSource(imageBuffer);
  let pixelMap: image.PixelMap;
  try {
    pixelMap = await imageSource.createPixelMap();
  } finally {
    await imageSource.release();
  }

  let blurred: image.PixelMap | undefined = undefined;
  try {
    const headFilter: effectKit.Filter = effectKit.createEffect(pixelMap);
    headFilter.blur(8);
    blurred = await headFilter.getEffectPixelMap();
    return blurred;
  } finally {
    if (pixelMap !== blurred) {
      await pixelMap.release();
    }
  }
}
