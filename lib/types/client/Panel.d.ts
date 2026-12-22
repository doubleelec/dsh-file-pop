export declare function Panel(props: {
    onDraggingChange: (v: 'file' | 'dir' | null) => void;
    fullscreen: boolean;
    onToggleFullscreen: () => void;
    useContextMenu?: () => {
        getTriggerProps: (target: any, handlers?: any, opener?: string) => any;
    };
    renderFactorySlot?: (name: string, props: any, options?: any) => React.ReactNode;
}): import("react").JSX.Element;
