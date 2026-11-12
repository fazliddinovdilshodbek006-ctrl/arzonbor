import { useEffect, useState } from 'react';
import { Check, ChevronDown, X } from 'lucide-react';
import type { RegionNode } from '@arzonbor/shared';
import { api } from '../api.js';
import { useTelegramBackButton } from '../telegram.js';
import { useLanguage } from '../i18n/LanguageContext.js';

/** Regions ArzonBor currently covers. Add more here as stores are connected. */
const ACTIVE_REGION_IDS = ['namangan-viloyati'];

interface CityPickerProps {
  onClose: () => void;
  onSelect: (region: { id: string; name: string }) => void;
  selectedRegionId: string;
}

function RegionRow({
  node,
  depth,
  selectedRegionId,
  onSelect,
  initiallyExpanded = false,
}: {
  initiallyExpanded?: boolean;
  node: RegionNode;
  depth: number;
  selectedRegionId: string;
  onSelect: (region: { id: string; name: string }) => void;
}) {
  const [expanded, setExpanded] = useState(initiallyExpanded);
  const hasChildren = node.children.length > 0;
  const isSelected = node.id === selectedRegionId;

  return (
    <div style={{ borderBottom: depth === 0 ? '1px solid var(--color-border-alt)' : 'none' }}>
      <div
        style={{
          padding: depth === 0 ? '11px 0' : '9px 0',
          display: 'flex',
          justifyContent: 'space-between',
          alignItems: 'center',
        }}
      >
        <button
          onClick={() => onSelect({ id: node.id, name: node.name })}
          style={{
            background: 'none',
            border: 'none',
            padding: 0,
            textAlign: 'left',
            fontWeight: isSelected ? 900 : depth === 0 ? 700 : 600,
            fontSize: depth === 0 ? 14 : 13.5,
            color: isSelected ? 'var(--color-primary)' : depth === 0 ? 'var(--color-muted-dark)' : 'var(--color-muted)',
            flex: 1,
          }}
        >
          {node.name}
        </button>
        <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
          {isSelected && <Check size={14} color="var(--color-primary)" strokeWidth={3} />}
          {hasChildren && (
            <button
              onClick={() => setExpanded((v) => !v)}
              style={{ background: 'none', border: 'none', color: 'var(--color-primary)', display: 'flex' }}
            >
              <ChevronDown size={13} strokeWidth={2.6} style={{ transform: expanded ? 'rotate(180deg)' : undefined }} />
            </button>
          )}
        </div>
      </div>
      {expanded && hasChildren && (
        <div style={{ paddingLeft: 14, display: 'flex', flexDirection: 'column', paddingBottom: 6 }}>
          {node.children.map((child) => (
            <RegionRow key={child.id} node={child} depth={depth + 1} selectedRegionId={selectedRegionId} onSelect={onSelect} />
          ))}
        </div>
      )}
    </div>
  );
}

export function CityPicker({ onClose, onSelect, selectedRegionId }: CityPickerProps) {
  const [regions, setRegions] = useState<RegionNode[]>([]);
  const { t } = useLanguage();

  useEffect(() => {
    api.getRegions().then((all) => setRegions(all.filter((r) => ACTIVE_REGION_IDS.includes(r.id)))).catch(() => setRegions([]));
  }, []);

  useTelegramBackButton(onClose, true);

  return (
    <>
      <div className="sheet-scrim" onClick={onClose} />
      <div className="sheet">
        <div style={{ width: 44, height: 5, background: 'var(--color-drag-handle)', borderRadius: 3, margin: '0 auto 14px' }} />
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 14 }}>
          <h2 style={{ fontSize: 22, fontWeight: 900, margin: 0 }}>{t.cityPicker.title}</h2>
          <button
            onClick={onClose}
            style={{ width: 30, height: 30, background: 'var(--color-border-alt)', border: 'none', borderRadius: '50%', display: 'flex', alignItems: 'center', justifyContent: 'center' }}
          >
            <X size={14} strokeWidth={2.4} />
          </button>
        </div>

        <div
          style={{
            background: 'var(--color-primary-tint)',
            borderRadius: 12,
            padding: '12px 14px',
            display: 'flex',
            justifyContent: 'space-between',
            alignItems: 'center',
            marginBottom: 4,
          }}
        >
          <span style={{ fontWeight: 900, color: 'var(--color-primary)' }}>{t.cityPicker.country}</span>
          <Check size={16} color="var(--color-primary)" strokeWidth={3} />
        </div>

        <div style={{ paddingLeft: 14, display: 'flex', flexDirection: 'column', overflowY: 'auto', flex: 1 }}>
          {regions.map((region) => (
            <RegionRow key={region.id} node={region} depth={0} selectedRegionId={selectedRegionId} onSelect={onSelect} initiallyExpanded={regions.length === 1} />
          ))}
        </div>
      </div>
    </>
  );
}
