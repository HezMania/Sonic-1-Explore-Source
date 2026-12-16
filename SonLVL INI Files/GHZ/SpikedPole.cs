using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Drawing;
using SonicRetro.SonLVL.API;

namespace S1ObjectDefinitions.GHZ
{
	class SpikedPole : ObjectDefinition
	{
		private List<Sprite> imgs = new List<Sprite>();

		public override void Init(ObjectData data)
		{
			// Default Pass 5 mapping. The game splits these 44 tiles across
			// four VRAM destinations. Here the source stays in file order.
			byte[] artfile = ObjectHelper.OpenArtFile("../artnem/Unused - GHZ Log.nem", CompressionType.Nemesis);
			int tile = 0;
			imgs.Clear();
			for (int i = 0; i < 8; i++)
			{
				int rows = (i == 2 || i == 6) ? 2 : 3;
				BitmapBits frame = new BitmapBits(16, rows * 8);
				for (int x = 0; x < 2; x++)
					for (int y = 0; y < rows; y++)
						frame.DrawBitmap(BitmapBits.FromTile(artfile, tile++), x * 8, y * 8);
				for (int j = 0; j < frame.Bits.Length; j++)
					if (frame.Bits[j] != 0) frame.Bits[j] += 32;
				imgs.Add(new Sprite(frame, -8, i < 2 || i == 7 ? -16 : -8));
			}
		}

		public override ReadOnlyCollection<byte> Subtypes
		{
			get { return new ReadOnlyCollection<byte>(new byte[] { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22 }); }
		}

		public override string Name
		{
			get { return "Rideable spike bridge"; }
		}

		public override bool RememberState
		{
			get { return false; }
		}

		public override byte DefaultSubtype { get { return 0x10; } }

		public override string SubtypeName(byte subtype)
		{
			return Math.Min(0x16, (int)subtype) + " spikes";
		}

		public override Sprite Image
		{
			get { return imgs[0]; }
		}

		public override Sprite SubtypeImage(byte subtype)
		{
			return imgs[0];
		}

		public override Sprite GetSprite(ObjectEntry obj)
		{
			List<Sprite> sprs = new List<Sprite>();
			int spikeoffset = (Math.Min(0x16, (int)obj.SubType) / 2) * 16;
			for (int i = 0; i < Math.Min(0x16, (int)obj.SubType); i++)
			{
				Sprite tmp = new Sprite(imgs[i & 7]);
				tmp.Offset(-spikeoffset, 0);
				sprs.Add(tmp);
				spikeoffset -= 0x10;
			}
			return new Sprite(sprs.ToArray());
		}

		private PropertySpec[] customProperties = new PropertySpec[] {
			new PropertySpec("Spikes", typeof(int), "Extended", null, null, GetSpikes, SetSpikes),
		};

		public override PropertySpec[] CustomProperties
		{
			get
			{
				return customProperties;
			}
		}

		private static object GetSpikes(ObjectEntry obj)
		{
			return Math.Min(0x16, (int)obj.SubType);
		}

		private static void SetSpikes(ObjectEntry obj, object value)
		{
			obj.SubType = (byte)(Math.Max(1, (Math.Min(0x16, (int)value))));
		}
	}
}
