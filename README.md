# RPG Maker VX Ace rvdata2 Toolkit

> ⚠️ **WARNING**: This toolkit may have instability when compiling data back to rvdata2 format. Always keep backups of your original files before making changes.

A set of Ruby tools for decompiling and compiling RPG Maker VX Ace data files (`.rvdata2`).

## Requirements

- Ruby 2.7+ (tested with Ruby 3.4)

## Files

| File | Description |
|------|-------------|
| `rpg_maker_data_classes.rb` | Core data class definitions (required by other tools) |
| `scripts_handler.rb` | Extract/compile Scripts.rvdata2 |
| `data_handler.rb` | Export/import generic data files (Items, Actors, etc.) |
| `map_handler.rb` | Export/import Map files with events |

## Usage

### Scripts Handler

Extract and compile game scripts (stored with Zlib compression).

```bash
# Extract all scripts to individual .rb files
ruby scripts_handler.rb extract Data/Scripts.rvdata2 Scripts_Output

# Extract all scripts to a single file
ruby scripts_handler.rb extract_single Data/Scripts.rvdata2 all_scripts.rb

# Compile scripts back to rvdata2
ruby scripts_handler.rb compile Scripts_Output Data/Scripts.rvdata2

# List all scripts
ruby scripts_handler.rb list Data/Scripts.rvdata2

# Search scripts by name or content
ruby scripts_handler.rb search Data/Scripts.rvdata2 "Game_Actor"

# View a specific script by index
ruby scripts_handler.rb view Data/Scripts.rvdata2 5
```

### Data Handler

Export and import database files (Actors, Items, Weapons, Armors, Skills, States, Enemies, Classes, Animations, Tilesets, CommonEvents, Troops, System, MapInfos).

```bash
# Export to JSON
ruby data_handler.rb export_json Data/Items.rvdata2 Items.json

# Export to YAML
ruby data_handler.rb export_yaml Data/Actors.rvdata2 Actors.yaml

# Export to human-readable text
ruby data_handler.rb export_text Data/Skills.rvdata2 Skills.txt

# Export detailed (individual JSON files per entry)
ruby data_handler.rb export_detailed Data/Enemies.rvdata2 Enemies_Export/

# Import from JSON
ruby data_handler.rb import_json Items.json Data/Items.rvdata2

# List all entries
ruby data_handler.rb list Data/Weapons.rvdata2

# Search by name
ruby data_handler.rb search Data/Items.rvdata2 "Potion"

# View specific entry by ID
ruby data_handler.rb view Data/Items.rvdata2 1
```

### Map Handler

Export and import map files with full event data.

```bash
# Export map (creates properties, tiles, events)
ruby map_handler.rb export Data/Map001.rvdata2 Map001_Export/

# Import map from folder
ruby map_handler.rb import Map001_Export/ Data/Map001.rvdata2

# Show map info
ruby map_handler.rb info Data/Map001.rvdata2
```

## Export Formats

### Scripts Export
- Individual `.rb` files with `_manifest.json` for ordering
- Or single combined file with script markers

### Data Export
- JSON: Full data with `_class` markers for object types
- YAML: Human-readable format
- Text: Readable report format
- Detailed: Individual JSON files per entry + index

### Map Export
- `map_properties.json` - Map settings (size, tileset, BGM, etc.)
- `tile_data.json` - All tile layers as 2D arrays
- `tile_visual.txt` - ASCII visualization of tiles
- `events/` - Individual event JSON + readable text files
- `map_report.txt` - Human-readable summary

## Data Types

The toolkit handles all RPG Maker VX Ace data types:
- **Table**: 1D/2D/3D tile data arrays
- **Color**: RGBA color values
- **Tone**: Screen tone (RGB + gray)
- **Audio**: BGM, BGS, ME, SE with name/volume/pitch

## License

MIT License - Free for personal and commercial use.
